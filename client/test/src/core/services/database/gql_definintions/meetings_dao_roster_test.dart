import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years/__generated__/fragments.gql.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/recording_graphql_link.dart';

void main() {
  group('the roster of a meeting', () {
    const meetingId = '00000000-0000-0000-0000-0000000000c1';
    const rosterPersonId = '00000000-0000-0000-0000-0000000000e1';
    final firstYear = StudyYear(order: 1, name: 'أولى ابتدائي');
    final secondYear = StudyYear(order: 2, name: 'ثانية ابتدائي');
    final thirdYear = StudyYear(order: 3, name: 'ثالثة ابتدائي');

    Query_historyMeetingRoster_historyMeetingRoster rosterRow({
      required bool asServant,
      List<int>? servedStudyYears,
    }) => Query_historyMeetingRoster_historyMeetingRoster(
      meetingId: meetingId.toUuid(),
      personId: rosterPersonId.toUuid(),
      name: 'مينا',
      gender: true,
      asServant: asServant,
      servedStudyYears: servedStudyYears,
    );

    MeetingsDAO daoServing(
      Query_historyMeetingRoster_historyMeetingRoster row,
    ) {
      final connectivity = BehaviorSubject.seeded(true);
      addTearDown(connectivity.close);

      return MeetingsDAO(
        db: DatabaseService(
          DBGraphQLClient(
            connectivityStream: connectivity,
            link: RecordingGraphQLLink(
              Query_historyMeetingRoster(
                historyMeetingRoster: [row],
                studyYears: [
                  for (final studyYear in [firstYear, secondYear, thirdYear])
                    Fragment_StudyYear(
                      order: studyYear.order,
                      name: studyYear.name,
                    ),
                ],
              ).toJson(),
            ),
            cache: GraphQLCache(),
            autoChangeFetchPolicy: false,
          ),
        ),
      );
    }

    test('a servant of two study years comes with both of them, '
        'named', () async {
      final dao = daoServing(
        rosterRow(
          asServant: true,
          servedStudyYears: [firstYear.order, thirdYear.order],
        ),
      );

      final roster = await dao.getMeetingRoster(
        meetingId: meetingId,
        groupByStudyYear: true,
      );

      expect(roster.single.servedStudyYears, [firstYear, thirdYear]);
    });

    test('a servant of a study year that no longer exists still comes with '
        'that study year', () async {
      const removedStudyYearOrder = 9;
      final dao = daoServing(
        rosterRow(asServant: true, servedStudyYears: [removedStudyYearOrder]),
      );

      final roster = await dao.getMeetingRoster(
        meetingId: meetingId,
        groupByStudyYear: true,
      );

      expect(
        roster.single.servedStudyYears.map((studyYear) => studyYear.order),
        [removedStudyYearOrder],
      );
    });

    test('a person on the roster comes with no served study years', () async {
      final dao = daoServing(rosterRow(asServant: false));

      final roster = await dao.getMeetingRoster(
        meetingId: meetingId,
        groupByStudyYear: true,
      );

      expect(roster.single.servedStudyYears, isEmpty);
    });
  });
}
