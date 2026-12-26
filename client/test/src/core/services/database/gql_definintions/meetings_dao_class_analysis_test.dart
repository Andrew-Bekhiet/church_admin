import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years/__generated__/fragments.gql.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/recording_graphql_link.dart';

void main() {
  group('the analysis of a class', () {
    final day = DateTime(2026, 7, 12);
    final secondYear = StudyYear(order: 2, name: 'ثانية ابتدائي');
    final thirdYear = StudyYear(order: 3, name: 'ثالثة ابتدائي');
    final fourthYear = StudyYear(order: 4, name: 'رابعة ابتدائي');

    MeetingsAnalysisSubject classSubject(
      Gender gender, {
      required StudyYear from,
      required StudyYear to,
    }) => MeetingsAnalysisSubject.class$(
      Class(
        id: '00000000-0000-0000-0000-0000000000d1',
        name: 'فصل',
        serviceId: '00000000-0000-0000-0000-0000000000b1',
        serviceGender: gender,
        studyYear: from,
        studyYearTo: to,
      ),
    );

    MeetingsDAO daoOver(Link link) {
      final connectivity = BehaviorSubject.seeded(true);
      addTearDown(connectivity.close);

      return MeetingsDAO(
        db: DatabaseService(
          DBGraphQLClient(
            connectivityStream: connectivity,
            link: link,
            cache: GraphQLCache(),
            autoChangeFetchPolicy: false,
          ),
        ),
      );
    }

    RecordingGraphQLLink linkServingServant({
      required List<StudyYear> ofMales,
      required List<StudyYear> ofFemales,
    }) => RecordingGraphQLLink(
      Query_meetingsRosterDemographics(
        historyMeetingRoster: [
          Query_meetingsRosterDemographics_historyMeetingRoster(
            personId: '00000000-0000-0000-0000-0000000000e1'.toUuid(),
            meetingId: '00000000-0000-0000-0000-0000000000c1'.toUuid(),
            asServant: true,
            gender: true,
            servedStudyYears: {
              for (final studyYear in [...ofMales, ...ofFemales])
                studyYear.order,
            }.toList(),
            studyYearsOfServedMales: [for (final y in ofMales) y.order],
            studyYearsOfServedFemales: [for (final y in ofFemales) y.order],
            attendanceHistory: const [],
          ),
        ],
        studyYears: [
          for (final studyYear in [secondYear, thirdYear, fourthYear])
            Fragment_StudyYear(order: studyYear.order, name: studyYear.name),
        ],
      ).toJson(),
    );

    Future<List<StudyYear>> servedStudyYearsIn(
      MeetingsAnalysisSubject subject, {
      required List<StudyYear> ofMales,
      required List<StudyYear> ofFemales,
    }) async {
      final dao = daoOver(
        linkServingServant(ofMales: ofMales, ofFemales: ofFemales),
      );
      final roster = await dao.getSingleDayRosterDemographics(
        subject: subject,
        day: day,
      );

      return roster.single.servedStudyYears;
    }

    test('counts a servant only under the study years of the class', () async {
      expect(
        await servedStudyYearsIn(
          classSubject(Gender.any, from: secondYear, to: thirdYear),
          ofMales: [thirdYear, fourthYear],
          ofFemales: [thirdYear, fourthYear],
        ),
        [thirdYear],
      );
    });

    test('of girls leaves out the study years where the servant serves '
        'boys', () async {
      expect(
        await servedStudyYearsIn(
          classSubject(Gender.female, from: thirdYear, to: fourthYear),
          ofMales: [thirdYear],
          ofFemales: [fourthYear],
        ),
        [fourthYear],
      );
    });

    test('of boys leaves out the study years where the servant serves '
        'girls', () async {
      expect(
        await servedStudyYearsIn(
          classSubject(Gender.male, from: thirdYear, to: fourthYear),
          ofMales: [thirdYear],
          ofFemales: [fourthYear],
        ),
        [thirdYear],
      );
    });

    test('asks for its own members and for whoever serves one of its study '
        'years, whatever the gender of the servant', () async {
      final link = linkServingServant(
        ofMales: [thirdYear],
        ofFemales: const [],
      );

      await daoOver(link).getSingleDayRosterDemographics(
        subject: classSubject(Gender.male, from: thirdYear, to: fourthYear),
        day: day,
      );

      expect(link.requests.single.variables['rosterWhere'], [
        {
          '_or': [
            {
              'asServant': {'_eq': false},
              'gender': {'_eq': true},
              'studyYearId': {
                '_gte': thirdYear.order,
                '_lte': fourthYear.order,
              },
            },
            {
              'studyYearsOfServedMales': {
                '_contains': [thirdYear.order],
              },
            },
            {
              'studyYearsOfServedMales': {
                '_contains': [fourthYear.order],
              },
            },
          ],
        },
      ]);
    });
  });
}
