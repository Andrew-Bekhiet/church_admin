import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_ids_dao.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/person_fingerprint_ids_cubit.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/person_fingerprint_ids_state.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/person_fingerprint_id.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/in_memory_fingerprint_ids_dao.dart';

class _MockFingerprintIdsDAO extends Mock implements FingerprintIdsDAO {}

void main() {
  group('PersonFingerprintIdsCubit loading', () {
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
    final offline = StateError('offline');
    final offlineStack = StackTrace.current;

    PersonFingerprintIdsCubit cubitOfPerson() => PersonFingerprintIdsCubit(
      personId: personId,
      fingerprintIdsDao: dao,
      loggingService: logging,
    );

    setUp(() {
      dao = _MockFingerprintIdsDAO();
      logging = FakeLoggingService();
      serverCodes = StreamController();
      addTearDown(() => unawaited(serverCodes.close()));
      when(
        () => dao.streamOfPerson(personId),
      ).thenAnswer((_) => serverCodes.stream);
    });

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'is loading until the server answers',
      build: cubitOfPerson,
      verify: (cubit) =>
          expect(cubit.state, const PersonFingerprintIdsLoading()),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'shows the codes the person holds',
      build: cubitOfPerson,
      act: (_) => serverCodes.add([gateFingerprintId, hallFingerprintId]),
      expect: () => [
        PersonFingerprintIdsLoaded(
          fingerprintIds: [gateFingerprintId, hallFingerprintId],
        ),
      ],
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'a load that fails before any code arrived is reported',
      build: cubitOfPerson,
      act: (_) => serverCodes.addError(StateError('offline')),
      verify: (cubit) => expect(
        cubit.state,
        isA<PersonFingerprintIdsFailedToLoad>().having(
          (state) => state.error,
          'error',
          isStateError,
        ),
      ),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'a load that fails later keeps the codes already shown',
      build: cubitOfPerson,
      act: (_) => serverCodes
        ..add([gateFingerprintId])
        ..addError(StateError('offline')),
      verify: (cubit) => expect(
        cubit.state,
        PersonFingerprintIdsLoaded(fingerprintIds: [gateFingerprintId]),
      ),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'a failed load sends its error and stack to logging',
      build: cubitOfPerson,
      act: (_) => serverCodes.addError(offline, offlineStack),
      verify: (_) => expect(
        logging.reportedExceptions.single,
        isA<LogRecord>()
            .having((r) => r.error, 'error', offline)
            .having((r) => r.stackTrace, 'stackTrace', same(offlineStack)),
      ),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'a load that fails while codes are shown still goes to logging',
      build: cubitOfPerson,
      act: (_) => serverCodes
        ..add([gateFingerprintId])
        ..addError(offline, offlineStack),
      verify: (_) => expect(
        logging.reportedExceptions.single,
        isA<LogRecord>().having((r) => r.error, 'error', offline),
      ),
    );

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'codes that arrive after a failed load are shown',
      build: cubitOfPerson,
      act: (_) => serverCodes
        ..addError(StateError('offline'))
        ..add([gateFingerprintId]),
      verify: (cubit) => expect(
        cubit.state,
        PersonFingerprintIdsLoaded(fingerprintIds: [gateFingerprintId]),
      ),
    );

    late InMemoryFingerprintIdsDAO unansweredServer;

    blocTest<PersonFingerprintIdsCubit, PersonFingerprintIdsState>(
      'a code submitted before the codes loaded is not sent',
      setUp: () {
        unansweredServer = InMemoryFingerprintIdsDAO(isAnsweringLoads: false);
        addTearDown(unansweredServer.dispose);
      },
      build: () => PersonFingerprintIdsCubit(
        personId: personId,
        fingerprintIdsDao: unansweredServer,
        loggingService: logging,
      ),
      act: (cubit) => cubit.addEmployeeCode(gateFingerprintId.employeeCode),
      verify: (_) =>
          expect(unansweredServer.employeeCodesOf(personId), isEmpty),
    );
  });
}
