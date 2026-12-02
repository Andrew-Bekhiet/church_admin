import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FingerprintLastSyncCubit extends Cubit<FingerprintLastSyncState> {
  late final StreamSubscription<DateTime?> _subscription;

  final LoggingService _loggingService;

  FingerprintLastSyncCubit({
    FingerprintSyncStatusDAO? fingerprintSyncStatus,
    LoggingService? loggingService,
  }) : _loggingService = loggingService ?? LoggingService.I,
       super(const FingerprintLastSyncLoading()) {
    _subscription =
        (fingerprintSyncStatus ?? DatabaseService.I.fingerprintSyncStatus)
            .streamLastSyncedAtOrNullIfNeverSynced()
            .listen(
              (lastSyncedAt) => emit(
                lastSyncedAt == null
                    ? const FingerprintLastSyncNever()
                    : FingerprintLastSyncKnown(lastSyncedAt),
              ),
              onError: _reportAndShowLoadError,
            );
  }

  void _reportAndShowLoadError(Object error, StackTrace stackTrace) {
    unawaited(
      _loggingService.exception(
        LogRecord(
          moduleName: '$FingerprintLastSyncCubit',
          eventName: 'streamLastSyncedAtOrNullIfNeverSynced',
          error: error,
          stackTrace: stackTrace,
        ),
      ),
    );
    emit(FingerprintLastSyncUnavailable(error));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();

    return super.close();
  }
}
