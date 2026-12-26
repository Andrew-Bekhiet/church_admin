import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';

void main() {
  const ownerId = '00000000-0000-0000-0000-0000000000a1';
  const meetingId = '00000000-0000-0000-0000-0000000000b1';

  late BehaviorSubject<bool> connectivity;

  setUp(() {
    initGlobalProviderContainer([
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
    ]);
    connectivity = BehaviorSubject.seeded(true);
  });

  tearDown(() async {
    await connectivity.close();
    resetGlobalProviderContainer();
  });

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
