import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/groups_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/services_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_logging_service.dart';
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
      queryableFields: const QueryableFields.all(),
      loggingService: FakeLoggingService(),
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
