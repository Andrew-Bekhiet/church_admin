import 'package:church_admin/src/features/attendance/domain/models/whole_scope.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_roster_member.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SingleDayRosterMember member(
    String personId, {
    required int studyYearId,
    Gender gender = Gender.any,
    bool attended = false,
  }) => SingleDayRosterMember(
    personId: personId,
    studyYearId: studyYearId,
    gender: gender,
    attended: attended,
  );

  SingleDayRosterMember servant(
    String personId, {
    required List<StudyYear> serves,
    bool attended = false,
  }) => SingleDayRosterMember(
    personId: personId,
    attended: attended,
    asServant: true,
    servedStudyYears: serves,
  );

  SingleDayMeetingsAttendanceAnalysis analysis({
    required List<SingleDayRosterMember> rosterMembers,
  }) => SingleDayMeetingsAttendanceAnalysis(
    title: 'خدمة',
    wholeScope: WholeScope.service,
    rosterMembers: rosterMembers,
    meetings: const [],
  );

  group('servants of a single day', () {
    final first = StudyYear(order: 1, name: 'أولى');
    final second = StudyYear(order: 2, name: 'ثانية');

    List<(StudyYear?, {int attended, int roster})> countsByStudyYear(
      SingleDayMeetingsAttendanceAnalysis analysis,
    ) => [
      for (final attendance in analysis.servantsAttendanceByStudyYear)
        (
          attendance.studyYear,
          attended: attendance.counts.attended,
          roster: attendance.counts.expected,
        ),
    ];

    test('a servant of two study years counts under both, and once in '
        'the total', () {
      final subject = analysis(
        rosterMembers: [
          servant('both', serves: [second, first], attended: true),
          servant('second only', serves: [second]),
        ],
      );

      expect(countsByStudyYear(subject), [
        (first, attended: 1, roster: 1),
        (second, attended: 1, roster: 2),
      ]);
      expect(subject.servants.map((s) => (s.personId, s.attended)), [
        ('both', true),
        ('second only', false),
      ]);
    });

    test('servants of the whole service come first, in a row of '
        'their own', () {
      final subject = analysis(
        rosterMembers: [
          servant('first only', serves: [first]),
          servant('whole service', serves: const [], attended: true),
        ],
      );

      expect(countsByStudyYear(subject), [
        (null, attended: 1, roster: 1),
        (first, attended: 0, roster: 1),
      ]);
    });

    test('a servant who is also a member counts once in the day', () {
      final subject = analysis(
        rosterMembers: [
          servant('p1', serves: const [], attended: true),
          member('p1', studyYearId: 1),
        ],
      );

      expect(subject.counts.expected, 1);
      expect(subject.counts.attended, 1);
    });

    test('a servant on the rosters of two meetings counts once, as '
        'attending when they attended either', () {
      final subject = analysis(
        rosterMembers: [
          servant('p1', serves: [first]),
          servant('p1', serves: [first], attended: true),
          servant('p2', serves: [first]),
        ],
      );

      expect(countsByStudyYear(subject), [(first, attended: 1, roster: 2)]);
    });

    test('a servant who serves one meeting as the whole service is not also '
        'counted under a study year', () {
      final subject = analysis(
        rosterMembers: [
          servant('p1', serves: [first]),
          servant('p1', serves: const []),
        ],
      );

      expect(countsByStudyYear(subject), [(null, attended: 0, roster: 1)]);
    });

    test('a member who attended only as a servant is absent from their '
        'class', () {
      final subject = analysis(
        rosterMembers: [
          servant('p1', serves: const [], attended: true),
          member('p1', studyYearId: first.order),
        ],
      );

      final rate = subject.classAttendanceRates.single;
      expect((rate.counts.attended, rate.counts.expected), (0, 1));
    });

    test('servants leave the rate of the class they serve as it is', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: first.order, gender: Gender.male),
          member(
            'p2',
            studyYearId: first.order,
            gender: Gender.male,
            attended: true,
          ),
          servant('s1', serves: [first], attended: true),
        ],
      );

      final rate = subject.classAttendanceRates.single;
      expect((rate.counts.attended, rate.counts.expected), (1, 2));
    });
  });
}
