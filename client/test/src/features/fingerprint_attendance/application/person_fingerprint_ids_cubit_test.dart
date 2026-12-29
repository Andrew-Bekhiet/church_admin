import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_ids_dao.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/fingerprint_ids_write.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/person_fingerprint_ids_cubit.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/person_fingerprint_ids_state.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/fingerprint_employee_code_already_linked_exception.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/fingerprint_id_not_removed_exception.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/person_fingerprint_id.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/in_memory_fingerprint_ids_dao.dart';

class _MockFingerprintIdsDAO extends Mock implements FingerprintIdsDAO {}

void main() {
  group('PersonFingerprintIdsCubit', () {
    const personId = 'person-id';
    const addedBy = User(uid: 'added-by-id', name: 'Added by');
    final gateFingerprintId = PersonFingerprintId(
      id: 'gate',
      employeeCode: '1042',
      addedAt: DateTime.utc(2026, 11, 6, 9),
      addedBy: addedBy,
    );
    final hallFingerprintId = PersonFingerprintId(
      id: 'hall',
      employeeCode: '77',
      addedAt: DateTime.utc(2026, 11, 13, 9),
      addedBy: addedBy,
    );

    late _MockFingerprintIdsDAO dao;
    late StreamController<List<PersonFingerprintId>> serverCodes;
    late FakeLoggingService logging;
    final writeRejected = StateError('write rejected');

    late InMemoryFingerprintIdsDAO server;

    PersonFingerprintIdsCubit cubitOnServer() => PersonFingerprintIdsCubit(
      personId: personId,
      fingerprintIdsDao: server,
      loggingService: logging,
    );

    PersonFingerprintIdsCubit cubitOfPerson() => PersonFingerprintIdsCubit(
      personId: personId,
      fingerprintIdsDao: dao,
      loggingService: logging,
    );

    FingerprintIdsWrite? writeOf(PersonFingerprintIdsState state) =>
        switch (state) {
          PersonFingerprintIdsLoaded(:final write) => write,
          PersonFingerprintIdsLoading() ||
          PersonFingerprintIdsFailedToLoad() => null,
        };

    setUp(() {
      dao = _MockFingerprintIdsDAO();
      logging = FakeLoggingService();
      serverCodes = StreamController();
      addTearDown(() => unawaited(serverCodes.close()));
      when(() => dao.streamOfPerson(personId))
          .thenAnswer((_) => serverCodes.stream);
      when(
        () => dao.addEmployeeCode(
          personId: any(named: 'personId'),
          employeeCode: any(named: 'employeeCode'),
        ),
      ).thenAnswer((_) async {});
      when(() => dao.remove(any())).thenAnswer((_) async {});
    });

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'an added code is linked to that person',
      setUp: () {
        server = InMemoryFingerprintIdsDAO();
        addTearDown(server.dispose);
      },
      build: cubitOnServer,
      seed: () => const PersonFingerprintIdsLoaded(fingerprintIds: []),
      act: (cubit) => cubit.addEmployeeCode(gateFingerprintId.employeeCode),
      verify: (_) => expect(server.employeeCodesOf(personId), [
        gateFingerprintId.employeeCode,
      ]),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'reports the code as added once the server accepts it',
      build: cubitOfPerson,
      seed: () => const PersonFingerprintIdsLoaded(fingerprintIds: []),
      act: (cubit) => cubit.addEmployeeCode(gateFingerprintId.employeeCode),
      verify: (cubit) => expect(
        writeOf(cubit.state),
        FingerprintEmployeeCodeAdded(gateFingerprintId.employeeCode),
      ),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'codes that arrive while a code is reported as added keep it reported',
      build: cubitOfPerson,
      seed: () => const PersonFingerprintIdsLoaded(fingerprintIds: []),
      act: (cubit) async {
        await cubit.addEmployeeCode(gateFingerprintId.employeeCode);
        serverCodes.add([gateFingerprintId]);
      },
      verify: (cubit) => expect(
        cubit.state,
        PersonFingerprintIdsLoaded(
          fingerprintIds: [gateFingerprintId],
          write: FingerprintEmployeeCodeAdded(gateFingerprintId.employeeCode),
        ),
      ),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'a second code can be added after the first one was added',
      build: cubitOfPerson,
      seed: () => const PersonFingerprintIdsLoaded(fingerprintIds: []),
      act: (cubit) async {
        await cubit.addEmployeeCode(gateFingerprintId.employeeCode);
        await cubit.addEmployeeCode(hallFingerprintId.employeeCode);
      },
      verify: (cubit) => expect(
        writeOf(cubit.state),
        FingerprintEmployeeCodeAdded(hallFingerprintId.employeeCode),
      ),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'a code that failed to save can be added on a second attempt',
      setUp: () {
        final outcomesOfAttempts = [
          () => Future<void>.error(Exception('offline')),
          Future<void>.value,
        ].iterator;
        when(
          () => dao.addEmployeeCode(
            personId: personId,
            employeeCode: gateFingerprintId.employeeCode,
          ),
        ).thenAnswer((_) {
          outcomesOfAttempts.moveNext();

          return outcomesOfAttempts.current();
        });
      },
      build: cubitOfPerson,
      seed: () => const PersonFingerprintIdsLoaded(fingerprintIds: []),
      act: (cubit) async {
        await cubit.addEmployeeCode(gateFingerprintId.employeeCode);
        await cubit.addEmployeeCode(gateFingerprintId.employeeCode);
      },
      verify: (cubit) => expect(
        writeOf(cubit.state),
        FingerprintEmployeeCodeAdded(gateFingerprintId.employeeCode),
      ),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'a write the server rejects sends its error and stack to logging',
      setUp: () => when(() => dao.remove(gateFingerprintId.id)).thenThrow(
        writeRejected,
      ),
      build: cubitOfPerson,
      seed: () =>
          PersonFingerprintIdsLoaded(fingerprintIds: [gateFingerprintId]),
      act: (cubit) => cubit.remove(gateFingerprintId),
      verify: (_) => expect(
        logging.reportedExceptions.single,
        isA<LogRecord>()
            .having((r) => r.error, 'error', writeRejected)
            .having((r) => r.stackTrace, 'stackTrace', isNotNull),
      ),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'a code already linked to someone is not sent to logging',
      setUp: () =>
          when(
            () => dao.addEmployeeCode(
              personId: personId,
              employeeCode: gateFingerprintId.employeeCode,
            ),
          ).thenThrow(
            FingerprintEmployeeCodeAlreadyLinkedException(
              employeeCode: gateFingerprintId.employeeCode,
              upstreamMessage: 'duplicate',
            ),
          ),
      build: cubitOfPerson,
      seed: () => const PersonFingerprintIdsLoaded(fingerprintIds: []),
      act: (cubit) => cubit.addEmployeeCode(gateFingerprintId.employeeCode),
      verify: (_) => expect(logging.reportedExceptions, isEmpty),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'a code already linked to someone is reported as already linked',
      setUp: () {
        when(
          () => dao.addEmployeeCode(
            personId: personId,
            employeeCode: gateFingerprintId.employeeCode,
          ),
        ).thenThrow(
          FingerprintEmployeeCodeAlreadyLinkedException(
            employeeCode: gateFingerprintId.employeeCode,
            upstreamMessage: 'duplicate',
          ),
        );
      },
      build: cubitOfPerson,
      seed: () => const PersonFingerprintIdsLoaded(fingerprintIds: []),
      act: (cubit) => cubit.addEmployeeCode(gateFingerprintId.employeeCode),
      verify: (cubit) => expect(
        writeOf(cubit.state),
        isA<FingerprintIdsWriteFailed>().having(
          (write) => write.error,
          'error',
          isA<FingerprintEmployeeCodeAlreadyLinkedException>(),
        ),
      ),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'a second code submitted while the first is still saving is not sent',
      setUp: () {
        final firstSave = Completer<void>();
        addTearDown(firstSave.complete);
        when(
          () => dao.addEmployeeCode(
            personId: personId,
            employeeCode: gateFingerprintId.employeeCode,
          ),
        ).thenAnswer((_) => firstSave.future);
      },
      build: cubitOfPerson,
      seed: () => const PersonFingerprintIdsLoaded(fingerprintIds: []),
      act: (cubit) async {
        unawaited(cubit.addEmployeeCode(gateFingerprintId.employeeCode));
        await cubit.addEmployeeCode(hallFingerprintId.employeeCode);
      },
      verify: (cubit) {
        expect(writeOf(cubit.state), const FingerprintIdsWriteInProgress());
        verifyNever(
          () => dao.addEmployeeCode(
            personId: personId,
            employeeCode: hallFingerprintId.employeeCode,
          ),
        );
      },
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'removing a code leaves the person with the other ones',
      setUp: () {
        server = InMemoryFingerprintIdsDAO(
          idsByPersonId: {
            personId: [gateFingerprintId, hallFingerprintId],
          },
        );
        addTearDown(server.dispose);
      },
      build: cubitOnServer,
      seed: () => const PersonFingerprintIdsLoaded(fingerprintIds: []),
      act: (cubit) => cubit.remove(hallFingerprintId),
      verify: (_) => expect(server.employeeCodesOf(personId), [
        gateFingerprintId.employeeCode,
      ]),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'reports the code as removed once the server removes it',
      build: cubitOfPerson,
      seed: () => const PersonFingerprintIdsLoaded(fingerprintIds: []),
      act: (cubit) => cubit.remove(hallFingerprintId),
      verify: (cubit) => expect(
        writeOf(cubit.state),
        FingerprintIdRemoved(hallFingerprintId.id),
      ),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'a removal the server refuses is reported',
      setUp: () => when(
        () => dao.remove(hallFingerprintId.id),
      ).thenThrow(FingerprintIdNotRemovedException(hallFingerprintId.id)),
      build: cubitOfPerson,
      seed: () => const PersonFingerprintIdsLoaded(fingerprintIds: []),
      act: (cubit) => cubit.remove(hallFingerprintId),
      verify: (cubit) => expect(
        writeOf(cubit.state),
        isA<FingerprintIdsWriteFailed>().having(
          (write) => write.error,
          'error',
          isA<FingerprintIdNotRemovedException>(),
        ),
      ),
    );
  });
}
