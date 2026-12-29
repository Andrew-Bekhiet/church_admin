import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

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
