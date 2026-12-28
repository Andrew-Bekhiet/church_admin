import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/recording_graphql_link.dart';

void main() {
  test('the full attendance of a meeting starts on the first day the export '
      'accepts', () async {
    const meeting = Meeting(
      id: '00000000-0000-0000-0000-000000000001',
      name: 'اجتماع',
      audience: MeetingAudience.personsAndServants,
      isArchived: false,
    );
    final connectivity = BehaviorSubject.seeded(true);
    addTearDown(connectivity.close);
    final link = RecordingGraphQLLink({'historyMeetings': <Json>[]});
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

    await dao.getFullAttendanceAnalysis(meeting);

    expect(link.requests.single.variables['dayFrom'], '2000-01-01');
  });
}
