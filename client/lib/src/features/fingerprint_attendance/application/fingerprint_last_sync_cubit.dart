import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_sync_status_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/fingerprint_last_sync_state.dart';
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
