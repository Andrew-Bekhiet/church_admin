import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/screen_capture_attempts_dao.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/screen_capture/domain/models/screen_capture_kind.dart';
import 'package:rxdart/rxdart.dart';

class ScreenCaptureAttemptsRecorder {
  static ScreenCaptureAttemptsRecorder get I =>
      globalProviderContainer.read(screenCaptureAttemptsRecorderProvider);

  final Stream<ScreenCaptureKind> _attemptEventsStream;
  final AuthBloc _authBloc;
  final ScreenCaptureAttemptsDAO _screenCaptureAttempts;
  final LoggingService _logging;

  ScreenCaptureAttemptsRecorder({
    required this._attemptEventsStream,
    required this._authBloc,
    required this._screenCaptureAttempts,
    required this._logging,
  });

  StreamSubscription<void> recordAttemptsWhileSignedIn() {
    return _attemptEventsStream
        .where((_) => _authBloc.currentUserData != null)
        .flatMap(
          (kind) =>
              Stream.fromFuture(_screenCaptureAttempts.recordAttempt(kind)),
        )
        .listen(null, onError: _reportUnrecordedAttempt);
  }

  void _reportUnrecordedAttempt(Object error, StackTrace stackTrace) {
    unawaited(
      _logging.error(
        LogRecord(
          moduleName: 'ScreenCaptureAttemptsRecorder',
          eventName: 'recordAttempt',
          error: error,
          stackTrace: stackTrace,
        ),
      ),
    );
  }
}
