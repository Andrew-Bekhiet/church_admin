import 'package:church_admin/church_admin.dart';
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
          '1 من 2',
          ('أولى', '1 من 1'),
          ('ثانية', '0 من 1'),
        ],
        [
          AttendanceRosterAudienceView.servants,
          '1 من 2',
          (WholeScope.service.servantsLabel, '0 من 1'),
          (first.name, '1 من 1'),
          (second.name, '1 من 1'),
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
          '1 من 1',
          ('فصل أولى', '1 من 1'),
          ('فصل أولى وثانية', '1 من 1'),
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
        subject.breakdowns.last.rows.single.name,
        WholeScope.group.servantsLabel,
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
        subject.breakdowns.single.rows.map((row) => row.countsByGenderLabel),
        ['خدام 1 من 2 · خادمات 0 من 1', 'خادمات 0 من 1'],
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
        subject.breakdowns.single.rows.single.countsByGenderLabel,
        'خدام 1 من 1 · خادمات 0 من 1',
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
    wholeScopeServantsLabel: wholeScope.servantsLabel,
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
        breakdown.counts.label,
        for (final row in breakdown.rows) (row.name, row.counts.label),
      ],
  ];
}
