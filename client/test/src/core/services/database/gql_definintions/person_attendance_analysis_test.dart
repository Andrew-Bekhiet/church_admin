import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/recording_graphql_link.dart';

void main() {
  const personId = '00000000-0000-0000-0000-0000000000e1';
  const mass = Meeting(
    id: '00000000-0000-0000-0000-0000000000a1',
    name: 'القداس',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
  );
  const otherMeetingId = '00000000-0000-0000-0000-0000000000a2';

  test('a roster row of a meeting that was not asked about is left out of the '
      "person's analysis", () async {
    final connectivity = BehaviorSubject.seeded(true);
    addTearDown(connectivity.close);
    final meetings = MeetingsDAO(
      db: DatabaseService(
        DBGraphQLClient(
          connectivityStream: connectivity,
          link: RecordingGraphQLLink(
            Query_attendanceAnalysis(
              historyMeetings: [],
              historyMeetingRoster: [
                for (final meetingId in [mass.id, otherMeetingId])
                  Query_attendanceAnalysis_historyMeetingRoster(
                    personId: personId.toUuid(),
                    asServant: false,
                    meetingId: meetingId.toUuid(),
                    attendanceHistory: [],
                  ),
              ],
            ).toJson(),
          ),
          cache: GraphQLCache(),
          autoChangeFetchPolicy: false,
        ),
        queryableFields: const QueryableFields.all(),
        loggingService: FakeLoggingService(),
      ),
    );

    final analyses = await meetings.getPersonAttendanceAnalysis(
      personId: personId,
      range: DateTimeRange(start: DateTime(2026), end: DateTime(2026, 2)),
      meetings: [mass],
    );

    expect(analyses.map((analysis) => analysis.meeting), [mass]);
  });
}
