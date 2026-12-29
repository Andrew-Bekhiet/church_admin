import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/meetings/domain/models/auto_attendance_schedule.dart';
import 'package:church_admin/src/features/meetings/domain/models/punch_window.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/recording_graphql_link.dart';

void main() {
  test(
    'the punch times Hasura sends reach the schedule as they were stored',
    () async {
      const meetingId = '7f3c1c1a-2f0e-4f57-9b52-3f3f2f9c1e01';
      const personId = '7f3c1c1a-2f0e-4f57-9b52-3f3f2f9c1e02';
      final connectivity = BehaviorSubject.seeded(true);
      addTearDown(connectivity.close);
      final dao = MeetingsDAO(
        db: DatabaseService(
          DBGraphQLClient(
            connectivityStream: connectivity,
            link: RecordingGraphQLLink(const {
              '__typename': 'query_root',
              'historyMeetingRoster': [
                {
                  '__typename': 'HistoryMeetingRoster',
                  'personId': personId,
                  'asServant': false,
                  'meetingId': meetingId,
                  'meeting': {
                    '__typename': 'HistoryMeetings',
                    'id': meetingId,
                    'name': 'مدارس الأحد',
                    'audience': 'personsAndServants',
                    'color': null,
                    'isArchived': false,
                    'showKodasCheckbox': true,
                    'autoAttendanceWeekday': DateTime.friday,
                    'autoAttendanceStartTime': '09:00:00',
                    'autoAttendanceEndTime': '11:30:00',
                    'autoCommunionStartTime': null,
                    'autoCommunionEndTime': null,
                    'autoAttendanceRecordsServants': true,
                    'serviceId': null,
                    'serviceGender': null,
                    'serviceStudyYear': null,
                    'groupId': null,
                    'service': null,
                    'studyYear': null,
                    'group': null,
                  },
                },
              ],
            }),
            cache: GraphQLCache(),
            autoChangeFetchPolicy: false,
          ),
          queryableFields: const QueryableFields.all(),
          loggingService: FakeLoggingService(),
        ),
      );

      final [meeting] = await dao.getPersonMeetings(personId: personId);

      expect(
        meeting.autoAttendanceSchedule,
        const AutoAttendanceSchedule(
          weekday: DateTime.friday,
          attendanceWindow: PunchWindow(
            start: TimeOfDay(hour: 9, minute: 0),
            end: TimeOfDay(hour: 11, minute: 30),
          ),
          recordsServants: true,
        ),
      );
    },
  );
}
