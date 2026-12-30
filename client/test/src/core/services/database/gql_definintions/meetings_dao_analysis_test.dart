import 'package:church_admin/src/core/services/database/db_graphql_client.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years/__generated__/fragments.gql.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/data_analysis/data/models/meeting_day.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;
import 'package:rxdart/rxdart.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/recording_graphql_link.dart';

void main() {
  group('the attendance analysis', () {
    final day = DateTime(2026, 7, 12);
    final secondYear = StudyYear(order: 2, name: 'ثانية ابتدائي');
    final thirdYear = StudyYear(order: 3, name: 'ثالثة ابتدائي');
    final fourthYear = StudyYear(order: 4, name: 'رابعة ابتدائي');

    test('of a class counts a servant only under the study years of the '
        'class', () async {
      expect(
        await _AnalysisFixtures.fetchServedStudyYears(
          _AnalysisFixtures.makeClassSubject(
            Gender.any,
            from: secondYear,
            to: thirdYear,
          ),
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
          await _AnalysisFixtures.fetchServedStudyYears(
            _AnalysisFixtures.makeClassSubject(
              Gender.female,
              from: thirdYear,
              to: fourthYear,
            ),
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
          await _AnalysisFixtures.fetchServedStudyYears(
            _AnalysisFixtures.makeClassSubject(
              Gender.male,
              from: thirdYear,
              to: fourthYear,
            ),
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
        await _AnalysisFixtures.fetchServedStudyYears(
          const MeetingsAnalysisSubject.service(
            Service(id: '00000000-0000-0000-0000-0000000000b1', name: 'خدمة'),
          ),
          ofMales: [secondYear],
          ofFemales: [fourthYear],
        ),
        [secondYear, fourthYear],
      );
    });

    for (final (gender, studyYearsField) in [
      (Gender.male, 'studyYearsOfServedMales'),
      (Gender.female, 'studyYearsOfServedFemales'),
      (Gender.any, 'servedStudyYears'),
    ]) {
      final subject = _AnalysisFixtures.makeClassSubject(
        gender,
        from: thirdYear,
        to: fourthYear,
      );

      test(
        'of a class open to ${gender.name} asks for the days of its own members and '
        'of whoever serves one of its study years',
        () async {
          final link = RecordingGraphQLLink(
            Query_meetingsAttendanceAnalysis(historyMeetings: const [])
                .toJson(),
          );

          await _AnalysisFixtures.makeDaoOver(link)
              .getMeetingsAttendanceAnalysis(
                subject: subject,
                range: DateTimeRange(start: day, end: day),
              );

          expect(link.requests.single.variables['daysWhere'], [
            {
              '_or': [
                {
                  'servedStudyYears': {'_isNull': true},
                  ..._AnalysisFixtures.makeClassMembersFilter(
                    isMale: gender.isMale,
                    from: thirdYear,
                    to: fourthYear,
                  ),
                },
                ..._AnalysisFixtures.makeServesAnyStudyYearFilters(
                  studyYearsField,
                  [thirdYear, fourthYear],
                ),
              ],
            },
          ]);
        },
      );

      test(
        'of a class open to ${gender.name} asks for the roster of its own members '
        'and of whoever serves one of its study years',
        () async {
          final link = _AnalysisFixtures.makeLinkServingServant(
            ofMales: [thirdYear],
            ofFemales: [thirdYear],
          );

          await _AnalysisFixtures.makeDaoOver(
            link,
          ).getSingleDayRosterDemographics(subject: subject, day: day);

          expect(link.requests.single.variables['rosterWhere'], [
            {
              '_or': [
                {
                  'asServant': {'_eq': false},
                  ..._AnalysisFixtures.makeClassMembersFilter(
                    isMale: gender.isMale,
                    from: thirdYear,
                    to: fourthYear,
                  ),
                },
                ..._AnalysisFixtures.makeServesAnyStudyYearFilters(
                  studyYearsField,
                  [thirdYear, fourthYear],
                ),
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
              autoAttendanceRecordsServants: false,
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

      final analysis = await _AnalysisFixtures.makeDaoOver(link)
          .getMeetingsAttendanceAnalysis(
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

      await _AnalysisFixtures.makeDaoOver(link).getMeetingsAttendanceAnalysis(
        subject: _AnalysisFixtures.makeClassSubject(
          Gender.any,
          from: thirdYear,
          to: fourthYear,
        ),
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

abstract final class _AnalysisFixtures {
  static MeetingsAnalysisSubject makeClassSubject(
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

  static MeetingsDAO makeDaoOver(Link link) {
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
        queryableFields: const QueryableFields.all(),
        loggingService: FakeLoggingService(),
      ),
    );
  }

  static RecordingGraphQLLink makeLinkServingServant({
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
            for (final studyYear in [...ofMales, ...ofFemales]) studyYear.order,
          }.toList(),
          studyYearsOfServedMales: [for (final y in ofMales) y.order],
          studyYearsOfServedFemales: [for (final y in ofFemales) y.order],
          attendanceHistory: const [],
        ),
      ],
      studyYears: [
        for (final studyYear in {...ofMales, ...ofFemales})
          Fragment_StudyYear(order: studyYear.order, name: studyYear.name),
      ],
    ).toJson(),
  );

  static Future<List<StudyYear>> fetchServedStudyYears(
    MeetingsAnalysisSubject subject, {
    required List<StudyYear> ofMales,
    required List<StudyYear> ofFemales,
  }) async {
    final dao = makeDaoOver(
      makeLinkServingServant(ofMales: ofMales, ofFemales: ofFemales),
    );
    final roster = await dao.getSingleDayRosterDemographics(
      subject: subject,
      day: DateTime(2026, 7, 12),
    );

    return roster.single.servedStudyYears;
  }

  static Json makeClassMembersFilter({
    required bool? isMale,
    required StudyYear from,
    required StudyYear to,
  }) => {
    if (isMale != null) 'gender': {'_eq': isMale},
    'studyYearId': {'_gte': from.order, '_lte': to.order},
  };

  static List<Json> makeServesAnyStudyYearFilters(
    String studyYearsField,
    List<StudyYear> studyYears,
  ) => [
    for (final studyYear in studyYears)
      {
        studyYearsField: {
          '_contains': [studyYear.order],
        },
      },
  ];
}
