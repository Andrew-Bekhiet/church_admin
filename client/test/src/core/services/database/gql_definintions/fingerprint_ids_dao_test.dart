import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_ids/__generated__/fragments.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_ids/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_ids/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/fingerprint_ids_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/users/__generated__/fragments.gql.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/fingerprint_employee_code_already_linked_exception.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/fingerprint_id_not_removed_exception.dart';
import 'package:church_admin/src/features/fingerprint_attendance/domain/models/person_fingerprint_id.dart';
import 'package:church_admin/src/features/user_management/data/models/user_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/erroring_graphql_link.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/recording_graphql_link.dart';
import '../../../../fakes/recording_subscription_link.dart';

void main() {
  group('FingerprintIdsDAO', () {
    const personId = '00000000-0000-0000-0000-0000000000e1';
    const fingerprintId = '00000000-0000-0000-0000-0000000000f1';

    final acceptedAdd = Mutation_addPersonFingerprintId(
      insertPersonsFingerprintIdsOne:
          Mutation_addPersonFingerprintId_insertPersonsFingerprintIdsOne(
            id: fingerprintId.toUuid(),
          ),
    ).toJson();
    final confirmedRemoval = Mutation_removePersonFingerprintId(
      deletePersonsFingerprintIdsByPk:
          Mutation_removePersonFingerprintId_deletePersonsFingerprintIdsByPk(
            id: fingerprintId.toUuid(),
          ),
    ).toJson();

    late BehaviorSubject<bool> connectivity;

    FingerprintIdsDAO daoOver(Link link) => FingerprintIdsDAO(
      db: DatabaseService(
        DBGraphQLClient(
          connectivityStream: connectivity,
          link: link,
          cache: GraphQLCache(),
          autoChangeFetchPolicy: false,
        ),
        queryableFields: const QueryableFields.all(),
        loggingService: FakeLoggingService(),
      ),
    );

    setUp(() {
      connectivity = BehaviorSubject.seeded(true);
      addTearDown(connectivity.close);
    });

    test('the fingerprint numbers of a person arrive as the server holds '
        'them', () async {
      const addedByUid = '00000000-0000-0000-0000-0000000000a1';
      final addedAt = DateTime.utc(2026, 11, 6, 9);
      final dao = daoOver(
        RecordingSubscriptionLink({
          'watchPersonFingerprintIds': Subscription_watchPersonFingerprintIds(
            personsFingerprintIds: [
              Fragment_PersonFingerprintId(
                id: fingerprintId.toUuid(),
                employeeCode: '1042',
                addedAt: addedAt,
                addedByUser: Fragment_User(
                  uid: addedByUid.toUuid(),
                  name: 'بوت البصمة',
                  userType: UserType.fingerprintBot.storedName,
                ),
              ),
            ],
          ).toJson(),
        }),
      );

      expect(await dao.streamOfPerson(personId).first, [
        isA<PersonFingerprintId>()
            .having((row) => row.id, 'id', fingerprintId)
            .having((row) => row.employeeCode, 'employeeCode', '1042')
            .having(
              (row) => row.addedAt.isAtSameMomentAs(addedAt),
              'addedAt is the moment the server holds',
              isTrue,
            )
            .having((row) => row.addedBy.uid, 'addedBy.uid', addedByUid)
            .having((row) => row.addedBy.name, 'addedBy.name', 'بوت البصمة')
            .having(
              (row) => row.addedBy.userType,
              'addedBy.userType',
              UserType.fingerprintBot,
            ),
      ]);
    });

    test('an add sends the person and the employee code', () async {
      final link = RecordingGraphQLLink(acceptedAdd);

      await daoOver(
        link,
      ).addEmployeeCode(personId: personId, employeeCode: '1042');

      expect(
        link.requests.single.variables,
        Variables_Mutation_addPersonFingerprintId(
          personId: personId.toUuid(),
          employeeCode: '1042',
        ).toJson(),
      );
    });

    test('an add the server accepts completes', () async {
      final dao = daoOver(
        RecordingGraphQLLink(acceptedAdd),
      );

      await expectLater(
        dao.addEmployeeCode(personId: personId, employeeCode: '1042'),
        completes,
      );
    });

    test('a code that breaks the unique employee code constraint is reported '
        'as already linked', () async {
      final dao = daoOver(
        ErroringGraphQLLink(
          'Uniqueness violation. duplicate key value violates unique '
          'constraint "persons_fingerprint_ids_employee_code_key"',
        ),
      );

      await expectLater(
        dao.addEmployeeCode(personId: personId, employeeCode: '1042'),
        throwsA(
          isA<FingerprintEmployeeCodeAlreadyLinkedException>().having(
            (exception) => exception.employeeCode,
            'employeeCode',
            '1042',
          ),
        ),
      );
    });

    test('any other rejected add keeps the server error', () async {
      final dao = daoOver(
        ErroringGraphQLLink(
          'check constraint of an insert/update permission has failed',
        ),
      );

      await expectLater(
        dao.addEmployeeCode(personId: personId, employeeCode: '1042'),
        throwsA(isA<OperationException>()),
      );
    });

    test('a removal that removed nothing is reported as not removed', () async {
      final dao = daoOver(
        RecordingGraphQLLink(Mutation_removePersonFingerprintId().toJson()),
      );

      await expectLater(
        dao.remove(fingerprintId),
        throwsA(isA<FingerprintIdNotRemovedException>()),
      );
    });

    test('a removal sends the id of the fingerprint number', () async {
      final link = RecordingGraphQLLink(confirmedRemoval);

      await daoOver(link).remove(fingerprintId);

      expect(
        link.requests.single.variables,
        Variables_Mutation_removePersonFingerprintId(
          id: fingerprintId.toUuid(),
        ).toJson(),
      );
    });

    test('a removal the server confirms completes', () async {
      final dao = daoOver(
        RecordingGraphQLLink(confirmedRemoval),
      );

      await expectLater(dao.remove(fingerprintId), completes);
    });
  });
}
