import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';

class UserDataWiper {
  final List<void Function()> _clears = [];

  StreamSubscription<bool>? _subscription;

  final LoggingService _loggingService;

  UserDataWiper({
    required Stream<AuthUser?> userChangesStream,
    required this._loggingService,
  }) {
    _subscription = userChangesStream
        .map((authUser) => authUser == null)
        .distinct()
        .skipWhile((isSignedOut) => isSignedOut)
        .where((isSignedOut) => isSignedOut)
        .listen((_) => unawaited(_wipe()));
  }

  void register(void Function() clear) => _clears.add(clear);

  Future<void> _wipe() async {
    for (final clear in _clears.reversed) {
      try {
        clear();
      } catch (error, stackTrace) {
        await _loggingService.exception(
          LogRecord(error: error, stackTrace: stackTrace),
        );
      }
    }
  }

  Future<void> dispose() async {
    _clears.clear();
    await _subscription?.cancel();
  }
}
