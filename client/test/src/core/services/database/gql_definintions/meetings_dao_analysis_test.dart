import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years/__generated__/fragments.gql.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/recording_graphql_link.dart';

void main() {
  group('the attendance analysis', () {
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

    test('of a class counts a servant only under the study years of the '
        'class', () async {
      expect(
        await servedStudyYearsIn(
          classSubject(Gender.any, from: secondYear, to: thirdYear),
          ofMales: [secondYear, fourthYear],
          ofFemales: [thirdYear],
        ),
        [secondYear, thirdYear],
      );
    });

    test(
      'of a class of girls leaves out the study years where the servant serves '
      'boys',
      () async {
        expect(
          await servedStudyYearsIn(
            classSubject(Gender.female, from: thirdYear, to: fourthYear),
            ofMales: [thirdYear],
            ofFemales: [fourthYear],
          ),
          [fourthYear],
        );
      },
    );

    test(
      'of a class of boys leaves out the study years where the servant serves '
      'girls',
      () async {
        expect(
          await servedStudyYearsIn(
            classSubject(Gender.male, from: thirdYear, to: fourthYear),
            ofMales: [thirdYear],
            ofFemales: [fourthYear],
          ),
          [thirdYear],
        );
      },
    );

    test('of a service counts a servant under every study year they '
        'serve', () async {
      expect(
        await servedStudyYearsIn(
          const MeetingsAnalysisSubject.service(
            Service(id: '00000000-0000-0000-0000-0000000000b1', name: 'خدمة'),
          ),
          ofMales: [secondYear],
          ofFemales: [fourthYear],
        ),
        [secondYear, fourthYear],
      );
    });

    Json yearsFilter({required bool? isMale}) => {
      if (isMale != null) 'gender': {'_eq': isMale},
      'studyYearId': {'_gte': thirdYear.order, '_lte': fourthYear.order},
    };

    List<Json> servesEitherStudyYear(String studyYearsField) => [
      for (final studyYear in [thirdYear, fourthYear])
        {
          studyYearsField: {
            '_contains': [studyYear.order],
          },
        },
    ];

    for (final (gender, studyYearsField) in [
      (Gender.male, 'studyYearsOfServedMales'),
      (Gender.female, 'studyYearsOfServedFemales'),
      (Gender.any, 'servedStudyYears'),
    ]) {
      final subject = classSubject(gender, from: thirdYear, to: fourthYear);

      test(
        'of a class of ${gender.groupLabel} asks for the days of its own members and '
        'of whoever serves one of its study years',
        () async {
          final link = RecordingGraphQLLink(
            Query_meetingsAttendanceAnalysis(historyMeetings: const [])
                .toJson(),
          );

          await daoOver(link).getMeetingsAttendanceAnalysis(
            subject: subject,
            range: DateTimeRange(start: day, end: day),
          );

          expect(link.requests.single.variables['daysWhere'], [
            {
              '_or': [
                {
                  'servedStudyYears': {'_isNull': true},
                  ...yearsFilter(isMale: gender.isMale),
                },
                ...servesEitherStudyYear(studyYearsField),
              ],
            },
          ]);
        },
      );

      test(
        'of a class of ${gender.groupLabel} asks for the roster of its own members '
        'and of whoever serves one of its study years',
        () async {
          final link = linkServingServant(
            ofMales: [thirdYear],
            ofFemales: [thirdYear],
          );

          await daoOver(
            link,
          ).getSingleDayRosterDemographics(subject: subject, day: day);

          expect(link.requests.single.variables['rosterWhere'], [
            {
              '_or': [
                {
                  'asServant': {'_eq': false},
                  ...yearsFilter(isMale: gender.isMale),
                },
                ...servesEitherStudyYear(studyYearsField),
              ],
            },
          ]);
        },
      );
    }

    test('of a service counts the persons, the servants and everyone who '
        'attended each day', () async {
      final link = RecordingGraphQLLink(
        Query_meetingsAttendanceAnalysis(
          historyMeetings: [
            Query_meetingsAttendanceAnalysis_historyMeetings(
              id: '00000000-0000-0000-0000-0000000000c1'.toUuid(),
              name: 'اجتماع',
              audience: MeetingAudience.personsAndServants.name,
              isArchived: false,
              showKodasCheckbox: false,
              days: [
                Query_meetingsAttendanceAnalysis_historyMeetings_days(
                  day: day,
                  personsCount: 5,
                  servantsCount: 2,
                  totalCount: 7,
                ),
              ],
            ),
          ],
        ).toJson(),
      );

      final analysis = await daoOver(link).getMeetingsAttendanceAnalysis(
        subject: const MeetingsAnalysisSubject.service(
          Service(id: '00000000-0000-0000-0000-0000000000b1', name: 'خدمة'),
        ),
        range: DateTimeRange(start: day, end: day),
      );

      expect(analysis.meetings.single.days, [
        MeetingDay(
          day: day,
          personsCount: 5,
          servantsCount: 2,
          totalCount: 7,
        ),
      ]);
    });

    test('of a class leaves out the meetings held for servants only', () async {
      final link = RecordingGraphQLLink(
        Query_meetingsAttendanceAnalysis(historyMeetings: const []).toJson(),
      );

      await daoOver(link).getMeetingsAttendanceAnalysis(
        subject: classSubject(Gender.any, from: thirdYear, to: fourthYear),
        range: DateTimeRange(start: day, end: day),
      );

      expect(
        link.requests.single.variables['where'],
        contains(
          containsPair('audience', {'_neq': MeetingAudience.onlyServants.name}),
        ),
      );
    });
  });
}
