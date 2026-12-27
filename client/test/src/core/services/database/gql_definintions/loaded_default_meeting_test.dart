import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/ordering_meetings_link.dart';

void main() {
  const meetingId = '7f3c1c1a-2f0e-4f57-9b52-3f3f2f9c1e01';
  const ownerId = '7f3c1c1a-2f0e-4f57-9b52-3f3f2f9c1e02';
  const fridayMeeting = Meeting(
    id: meetingId,
    name: 'اجتماع الجمعة',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
  );

  setUp(
    () => initGlobalProviderContainer([
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
    ]),
  );
  tearDown(resetGlobalProviderContainer);

  DatabaseService createDatabaseForMeeting(Meeting meeting) {
    final connectivity = BehaviorSubject.seeded(true);
    addTearDown(connectivity.close);

    return DatabaseService(
      DBGraphQLClient(
        connectivityStream: connectivity,
        link: OrderingMeetingsLink(meetings: [meeting]),
        cache: GraphQLCache(),
        autoChangeFetchPolicy: false,
      ),
    );
  }

  test('a loaded service knows which meeting is its default', () async {
    final loaded = await ServicesDAO(
      db: createDatabaseForMeeting(
        fridayMeeting.copyWith(
          service: const Service(
            id: ownerId,
            name: 'خدمة ابتدائي',
            defaultMeetingId: meetingId,
          ),
        ),
      ),
    ).streamSingleById(id: ownerId).first;

    expect(loaded?.defaultMeetingId, meetingId);
  });

  test('a loaded group knows which meeting is its default', () async {
    final loaded = await GroupsDAO(
      db: createDatabaseForMeeting(
        fridayMeeting.copyWith(
          group: const Group(
            id: ownerId,
            name: 'كورال',
            defaultMeetingId: meetingId,
          ),
        ),
      ),
    ).streamSingleById(id: ownerId).first;

    expect(loaded?.defaultMeetingId, meetingId);
  });
}
