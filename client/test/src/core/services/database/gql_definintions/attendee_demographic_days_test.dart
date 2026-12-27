import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/recording_graphql_link.dart';

void main() {
  test('the persons who attended a meeting are read with their day, study year '
      'and gender', () async {
    const meeting = Meeting(
      id: '00000000-0000-0000-0000-000000000001',
      name: 'اجتماع',
      audience: MeetingAudience.personsAndServants,
      isArchived: false,
    );
    final fourthYear = StudyYear(order: 4, name: 'رابعة ابتدائي');
    final connectivity = BehaviorSubject.seeded(true);
    addTearDown(connectivity.close);
    final link = RecordingGraphQLLink({
      'historyMeetingDays': [
        {
          '__typename': 'HistoryMeetingDays',
          'day': '2026-10-02',
          'studyYear': {
            '__typename': 'StudyYears',
            'order': fourthYear.order,
            'name': fourthYear.name,
          },
          'gender': false,
        },
        {
          '__typename': 'HistoryMeetingDays',
          'day': '2026-10-09',
          'studyYear': null,
          'gender': null,
        },
      ],
    });
    final dao = MeetingsDAO(
      db: DatabaseService(
        DBGraphQLClient(
          connectivityStream: connectivity,
          link: link,
          cache: GraphQLCache(),
          autoChangeFetchPolicy: false,
        ),
      ),
    );

    final attendeeDemographicDays = await dao.getAttendeeDemographicDays(
      meeting,
    );

    expect(link.requests.single.variables, {'meetingId': meeting.id});
    expect(attendeeDemographicDays, [
      AttendeeDemographicDay(
        day: DateTime(2026, 10, 2),
        studyYear: fourthYear,
        gender: Gender.female,
      ),
      AttendeeDemographicDay(day: DateTime(2026, 10, 9), gender: Gender.any),
    ]);
  });
}
