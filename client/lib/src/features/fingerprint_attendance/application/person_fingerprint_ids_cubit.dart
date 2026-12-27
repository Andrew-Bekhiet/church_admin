import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_ids_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/fingerprint_ids_write.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/person_fingerprint_ids_state.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/fingerprint_employee_code_already_linked_exception.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/person_fingerprint_id.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PersonFingerprintIdsCubit extends Cubit<PersonFingerprintIdsState> {
  final String _personId;
  final FingerprintIdsDAO _fingerprintIdsDao;
  final LoggingService _loggingService;
  late final StreamSubscription<List<PersonFingerprintId>> _subscription;

  PersonFingerprintIdsCubit({
    required this._personId,
    FingerprintIdsDAO? fingerprintIdsDao,
    LoggingService? loggingService,
  }) : _fingerprintIdsDao =
           fingerprintIdsDao ?? DatabaseService.I.fingerprintIds,
       _loggingService = loggingService ?? LoggingService.I,
       super(const PersonFingerprintIdsLoading()) {
    _subscription = _fingerprintIdsDao
        .streamOfPerson(_personId)
        .listen(
          (fingerprintIds) => emit(switch (state) {
            final PersonFingerprintIdsLoaded state => state.copyWith(
              fingerprintIds: fingerprintIds,
            ),
            _ => PersonFingerprintIdsLoaded(fingerprintIds: fingerprintIds),
          }),
          onError: _reportLoadErrorAndShowItUnlessFingerprintIdsAreShown,
        );
  }

  Future<void> addEmployeeCode(String employeeCode) =>
      _runWriteIfStateAcceptsWrites(() async {
        await _fingerprintIdsDao.addEmployeeCode(
          personId: _personId,
          employeeCode: employeeCode,
        );

        return FingerprintEmployeeCodeAdded(employeeCode);
      });

  Future<void> remove(PersonFingerprintId fingerprintId) =>
      _runWriteIfStateAcceptsWrites(() async {
        await _fingerprintIdsDao.remove(fingerprintId.id);

        return FingerprintIdRemoved(fingerprintId.id);
      });

  void _reportLoadErrorAndShowItUnlessFingerprintIdsAreShown(
    Object error,
    StackTrace stackTrace,
  ) {
    _reportError('streamOfPerson', error, stackTrace);
    if (state is PersonFingerprintIdsLoaded) return;

    emit(PersonFingerprintIdsFailedToLoad(error: error));
  }

  Future<void> _runWriteIfStateAcceptsWrites(
    Future<FingerprintIdsWrite> Function() write,
  ) async {
    if (!state.acceptsWrites) return;

    _emitWriteIfLoaded(const FingerprintIdsWriteInProgress());

    FingerprintIdsWrite finishedWrite;
    try {
      finishedWrite = await write();
    } on FingerprintEmployeeCodeAlreadyLinkedException catch (error) {
      finishedWrite = FingerprintIdsWriteFailed(error);
    } catch (error, stackTrace) {
      _reportError('write', error, stackTrace);
      finishedWrite = FingerprintIdsWriteFailed(error);
    }

    if (isClosed) return;

    _emitWriteIfLoaded(finishedWrite);
  }

  void _reportError(String eventName, Object error, StackTrace stackTrace) =>
      unawaited(
        _loggingService.exception(
          LogRecord(
            moduleName: '$PersonFingerprintIdsCubit',
            eventName: eventName,
            error: error,
            stackTrace: stackTrace,
          ),
        ),
      );

  void _emitWriteIfLoaded(FingerprintIdsWrite write) {
    if (state case final PersonFingerprintIdsLoaded loaded) {
      emit(loaded.copyWith(write: write));
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();

    return super.close();
  }
}
