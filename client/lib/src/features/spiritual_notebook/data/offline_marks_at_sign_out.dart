import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_mark_queue.dart';

/// The marks kept offline at a sign-out: sent to the Core while the user is
/// still signed in, then forgotten. The auth repository runs [sendThenForget]
/// before every sign-out, whichever screen asks for it.
class OfflineMarksAtSignOut {
  static const Duration _sendTimeout = Duration(seconds: 10);

  final OfflineMarkQueue _offlineMarkQueue;
  final CoreNotebookApi _notebookApi;
  final LoggingService _loggingService;
  int _lostAtLastSignOut = 0;

  /// How many marks the last sign-out lost: refused by the Core or never
  /// sent.
  int get lostAtLastSignOut => _lostAtLastSignOut;

  OfflineMarksAtSignOut({
    required this._offlineMarkQueue,
    required this._notebookApi,
    required this._loggingService,
  });

  /// Sends the queued marks, then forgets the rest. A send that takes too
  /// long or breaks loses what is left instead of holding up or failing the
  /// sign-out.
  Future<void> sendThenForget() async {
    _lostAtLastSignOut = await _sendThenCountLost();
  }

  Future<int> _sendThenCountLost() async {
    try {
      return await _offlineMarkQueue
          .sendQueuedMarksThenClear(_notebookApi.sendQueuedMark)
          .timeout(_sendTimeout);
    } on TimeoutException {
      return _forgetQueuedMarks();
    } on Object catch (error, stackTrace) {
      unawaited(
        _loggingService.exception(
          LogRecord(error: error, stackTrace: stackTrace),
        ),
      );

      return _forgetQueuedMarks();
    }
  }

  Future<int> _forgetQueuedMarks() async {
    final unsent = await _offlineMarkQueue.readAll();
    await _offlineMarkQueue.clear();

    return unsent.length;
  }
}
