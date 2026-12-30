import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_update_not_saved_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_logging_service.dart';

void main() {
  const ownerId = '00000000-0000-0000-0000-0000000000a1';
  const meetingId = '00000000-0000-0000-0000-0000000000b1';

  late BehaviorSubject<bool> connectivity;

  setUp(() => connectivity = BehaviorSubject.seeded(true));

  tearDown(() => connectivity.close());

  DatabaseService databaseRefusing(String mutationField) => DatabaseService(
    DBGraphQLClient(
      connectivityStream: connectivity,
      link: Link.function(
        (request, [forward]) => Stream.value(
          Response(
            data: {'__typename': 'mutation_root', mutationField: null},
            response: const {},
          ),
        ),
      ),
      cache: GraphQLCache(),
    ),
    queryableFields: const QueryableFields.all(),
    loggingService: FakeLoggingService(),
  );

  test('a service that refuses its new default meeting says so', () async {
    final database = databaseRefusing('updateServicesByPk');

    await expectLater(
      database.services.changeDefaultMeeting(
        serviceId: ownerId,
        defaultMeetingId: meetingId,
      ),
      throwsA(isA<ObjectUpdateNotSavedException>()),
    );
  });

  test('a group that refuses its new default meeting says so', () async {
    final database = databaseRefusing('updateGroupsByPk');

    await expectLater(
      database.groups.changeDefaultMeeting(
        groupId: ownerId,
        defaultMeetingId: meetingId,
      ),
      throwsA(isA<ObjectUpdateNotSavedException>()),
    );
  });
}
