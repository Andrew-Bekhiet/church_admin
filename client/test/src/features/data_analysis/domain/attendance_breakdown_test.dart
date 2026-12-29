import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/attendance/domain/models/whole_scope.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_roster_member.dart';
import 'package:church_admin/src/features/data_analysis/presentation/utils/attendance_breakdown_row_texts.dart';
import 'package:church_admin/src/features/data_analysis/presentation/utils/attendance_counts_label.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('the breakdowns of a single day', () {
    final first = StudyYear(order: 1, name: 'أولى');
    final second = StudyYear(order: 2, name: 'ثانية');

    test('hold the persons by class, then the servants by served study year '
        'with each servant once in the total', () {
      final subject = _BreakdownFixtures.createSingleDayAnalysis(
        rosterMembers: [
          _BreakdownFixtures.createPersonRosterMember(
            'p1',
            studyYearId: 1,
            studyYearName: 'أولى',
            attended: true,
          ),
          _BreakdownFixtures.createPersonRosterMember(
            'p2',
            studyYearId: 2,
            studyYearName: 'ثانية',
          ),
          _BreakdownFixtures.createServantRosterMember(
            'both',
            serves: [first, second],
            attended: true,
          ),
          _BreakdownFixtures.createServantRosterMember(
            'whole service',
            serves: const [],
          ),
        ],
      );

      expect(_BreakdownFixtures.describeBreakdowns(subject), [
        [
          AttendanceRosterAudienceView.persons,
          '١ من ٢',
          ('أولى', '١ من ١'),
          ('ثانية', '٠ من ١'),
        ],
        [
          AttendanceRosterAudienceView.servants,
          '١ من ٢',
          ('خدام كل السنوات', '٠ من ١'),
          (first.name, '١ من ١'),
          (second.name, '١ من ١'),
        ],
      ]);
    });

    test('count a person once even when two classes hold them', () {
      final subject = _BreakdownFixtures.createSingleDayAnalysis(
        rosterMembers: [
          _BreakdownFixtures.createPersonRosterMember(
            'p1',
            studyYearId: 1,
            attended: true,
          ),
        ],
        classes: [
          const Class(id: 'c1', name: 'فصل أولى', serviceStudyYear: 1),
          const Class(
            id: 'c2',
            name: 'فصل أولى وثانية',
            serviceStudyYear: 1,
            serviceStudyYearTo: 2,
          ),
        ],
      );

      expect(_BreakdownFixtures.describeBreakdowns(subject), [
        [
          AttendanceRosterAudienceView.persons,
          '١ من ١',
          ('فصل أولى', '١ من ١'),
          ('فصل أولى وثانية', '١ من ١'),
        ],
      ]);
    });

    test('name the servants of a group after the group', () {
      final subject = _BreakdownFixtures.createSingleDayAnalysis(
        rosterMembers: [
          _BreakdownFixtures.createPersonRosterMember('p1', studyYearId: 1),
          _BreakdownFixtures.createServantRosterMember('s1', serves: const []),
        ],
        wholeScope: WholeScope.group,
      );

      expect(
        subject.breakdowns.last.rows.single.nameIn(t),
        'خدام المجموعة',
      );
    });

    test('split the servants of a row into men and women, leaving out a '
        'gender nobody has', () {
      final subject = _BreakdownFixtures.createSingleDayAnalysis(
        rosterMembers: [
          _BreakdownFixtures.createServantRosterMember(
            'm1',
            serves: [first],
            gender: Gender.male,
            attended: true,
          ),
          _BreakdownFixtures.createServantRosterMember(
            'm2',
            serves: [first],
            gender: Gender.male,
          ),
          _BreakdownFixtures.createServantRosterMember(
            'w1',
            serves: [first],
            gender: Gender.female,
          ),
          _BreakdownFixtures.createServantRosterMember(
            'w2',
            serves: [second],
            gender: Gender.female,
          ),
        ],
      );

      expect(
        subject.breakdowns.single.rows.map((row) => row.countsByGenderIn(t)),
        ['خدام ١ من ٢ · خادمات ٠ من ١', 'خادمات ٠ من ١'],
      );
    });

    test('split the servants of a single row into men and women', () {
      final subject = _BreakdownFixtures.createSingleDayAnalysis(
        rosterMembers: [
          _BreakdownFixtures.createServantRosterMember(
            'm1',
            serves: const [],
            gender: Gender.male,
            attended: true,
          ),
          _BreakdownFixtures.createServantRosterMember(
            'w1',
            serves: const [],
            gender: Gender.female,
          ),
        ],
      );

      expect(
        subject.breakdowns.single.rows.single.countsByGenderIn(t),
        'خدام ١ من ١ · خادمات ٠ من ١',
      );
    });

    test('are left out when a single row would only repeat the counts of the '
        'day', () {
      for (final gender in Gender.values) {
        final subject = _BreakdownFixtures.createSingleDayAnalysis(
          rosterMembers: [
            _BreakdownFixtures.createServantRosterMember(
              's1',
              serves: const [],
              gender: gender,
            ),
            _BreakdownFixtures.createServantRosterMember(
              's2',
              serves: const [],
              gender: gender,
              attended: true,
            ),
          ],
        );

        expect(subject.breakdowns, isEmpty);
      }
    });
  });
}

abstract final class _BreakdownFixtures {
  static SingleDayRosterMember createPersonRosterMember(
    String personId, {
    int? studyYearId,
    String? studyYearName,
    bool attended = false,
  }) => SingleDayRosterMember(
    personId: personId,
    studyYearId: studyYearId,
    studyYearName: studyYearName,
    attended: attended,
  );

  static SingleDayRosterMember createServantRosterMember(
    String personId, {
    required List<StudyYear> serves,
    Gender gender = Gender.any,
    bool attended = false,
  }) => SingleDayRosterMember(
    personId: personId,
    gender: gender,
    attended: attended,
    asServant: true,
    servedStudyYears: serves,
  );

  static SingleDayMeetingsAttendanceAnalysis createSingleDayAnalysis({
    required List<SingleDayRosterMember> rosterMembers,
    List<Class> classes = const [],
    WholeScope wholeScope = WholeScope.service,
  }) => SingleDayMeetingsAttendanceAnalysis(
    title: 'خدمة',
    wholeScope: wholeScope,
    rosterMembers: rosterMembers,
    classes: classes,
    meetings: const [],
  );

  static List<List<Object>> describeBreakdowns(
    SingleDayMeetingsAttendanceAnalysis analysis,
  ) => [
    for (final breakdown in analysis.breakdowns)
      [
        breakdown.audience,
        breakdown.counts.labelIn(t),
        for (final row in breakdown.rows)
          (row.nameIn(t), row.counts.labelIn(t)),
      ],
  ];
}
