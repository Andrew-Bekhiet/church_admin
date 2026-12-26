import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Meeting meeting(String id, String name) => Meeting(
    id: id,
    name: name,
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
  );

  SingleDayRosterMember member(
    String personId, {
    int? studyYearId,
    Gender gender = Gender.any,
    String? studyYearName,
    bool attended = false,
  }) => SingleDayRosterMember(
    personId: personId,
    studyYearId: studyYearId,
    gender: gender,
    studyYearName: studyYearName,
    attended: attended,
  );

  SingleDayRosterMember servant(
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

  Class class$({
    required String name,
    Color? color,
    int? studyYearOrder,
    int? studyYearToOrder,
    Gender serviceGender = Gender.any,
  }) => Class(
    id: name,
    name: name,
    color: color,
    serviceStudyYear: studyYearOrder,
    serviceStudyYearTo: studyYearToOrder,
    serviceGender: serviceGender,
    studyYear: studyYearOrder == null
        ? null
        : StudyYear(order: studyYearOrder, name: 'سنة $studyYearOrder'),
  );

  SingleDayMeetingsAttendanceAnalysis analysis({
    required List<SingleDayRosterMember> rosterMembers,
    List<Class> classes = const [],
    WholeScopeServants wholeScopeServants = WholeScopeServants.ofService,
  }) => SingleDayMeetingsAttendanceAnalysis(
    title: 'خدمة',
    wholeScopeServants: wholeScopeServants,
    rosterMembers: rosterMembers,
    classes: classes,
    meetings: [
      MeetingAttendanceSummary(
        meeting: meeting('m1', 'اجتماع'),
        demographics: const [],
      ),
    ],
  );

  group('SingleDayMeetingsAttendanceAnalysis distinct-person counting', () {
    test('a person attending two meetings counts once', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 1, attended: true),
          member('p1', studyYearId: 1, attended: true),
          member('p2', studyYearId: 1),
        ],
      );

      expect(subject.rosterSize, 2);
      expect(subject.attendedPersonsCount, 1);
      expect(subject.overallAttendanceRate, closeTo(1 / 2, 1e-9));
    });

    test('servant and member rows of one person count once', () {
      final subject = analysis(
        rosterMembers: [
          servant('p1', serves: const [], attended: true),
          member('p1', studyYearId: 1),
        ],
      );

      expect(subject.rosterSize, 1);
      expect(subject.attendedPersonsCount, 1);
    });

    test('a person is counted attended when any of their rows attended', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 1),
          member('p1', studyYearId: 1, attended: true),
        ],
      );

      expect(subject.attendedPersonsCount, 1);
    });

    test('overallAttendanceRate is null when the roster is empty', () {
      final subject = analysis(rosterMembers: []);

      expect(subject.rosterSize, 0);
      expect(subject.overallAttendanceRate, isNull);
    });
  });

  group('servants of a single day', () {
    final first = StudyYear(order: 1, name: 'أولى');
    final second = StudyYear(order: 2, name: 'ثانية');

    List<(StudyYear?, {int attended, int roster})> countsByStudyYear(
      SingleDayMeetingsAttendanceAnalysis analysis,
    ) => [
      for (final attendance in analysis.servantsAttendanceByStudyYear)
        (
          attendance.studyYear,
          attended: attendance.attendedCount,
          roster: attendance.rosterCount,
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
      expect((rate.attendedCount, rate.rosterCount), (0, 1));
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
      expect((rate.attendedCount, rate.rosterCount), (1, 2));
    });
  });

  group('the breakdowns of a single day', () {
    final first = StudyYear(order: 1, name: 'أولى');
    final second = StudyYear(order: 2, name: 'ثانية');

    List<List<Object>> countsOf(SingleDayMeetingsAttendanceAnalysis analysis) =>
        [
          for (final breakdown in analysis.breakdowns)
            [
              breakdown.audience,
              breakdown.counts.label,
              for (final row in breakdown.rows) (row.name, row.counts.label),
            ],
        ];

    test('hold the persons by class, then the servants by served study year '
        'with each servant once in the total', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 1, studyYearName: 'أولى', attended: true),
          member('p2', studyYearId: 2, studyYearName: 'ثانية'),
          servant('both', serves: [first, second], attended: true),
          servant('whole service', serves: const []),
        ],
      );

      expect(countsOf(subject), [
        [
          AttendanceRosterAudienceView.persons,
          '1 من 2',
          ('أولى', '1 من 1'),
          ('ثانية', '0 من 1'),
        ],
        [
          AttendanceRosterAudienceView.servants,
          '1 من 2',
          (WholeScopeServants.ofService.label, '0 من 1'),
          (first.name, '1 من 1'),
          (second.name, '1 من 1'),
        ],
      ]);
    });

    test('count a person once even when two classes hold them', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 1, attended: true),
        ],
        classes: [
          class$(name: 'فصل أولى', studyYearOrder: 1, studyYearToOrder: 1),
          class$(
            name: 'فصل أولى وثانية',
            studyYearOrder: 1,
            studyYearToOrder: 2,
          ),
        ],
      );

      expect(countsOf(subject), [
        [
          AttendanceRosterAudienceView.persons,
          '1 من 1',
          ('فصل أولى', '1 من 1'),
          ('فصل أولى وثانية', '1 من 1'),
        ],
      ]);
    });

    test('name the servants of a group after the group', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 1),
          servant('s1', serves: const []),
        ],
        wholeScopeServants: WholeScopeServants.ofGroup,
      );

      expect(
        subject.breakdowns.last.rows.single.name,
        WholeScopeServants.ofGroup.label,
      );
    });

    test('are left out when a single row would only repeat the counts of the '
        'day', () {
      final subject = analysis(
        rosterMembers: [
          servant('s1', serves: [first]),
          servant('s2', serves: [first], attended: true),
        ],
      );

      expect(subject.breakdowns, isEmpty);
    });

    test('split the servants of a row into men and women, leaving out a '
        'gender nobody has', () {
      final subject = analysis(
        rosterMembers: [
          servant('m1', serves: [first], gender: Gender.male, attended: true),
          servant('m2', serves: [first], gender: Gender.male),
          servant('w1', serves: [first], gender: Gender.female),
          servant('w2', serves: [second], gender: Gender.female),
        ],
      );

      expect(
        subject.breakdowns.single.rows.map((row) => row.countsByGenderLabel),
        ['خدام 1 من 2 · خادمات 0 من 1', 'خادمات 0 من 1'],
      );
    });
  });

  group('SingleDayMeetingsAttendanceAnalysis per-class rates', () {
    test('per-class rate divides distinct attendees by distinct roster', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 1, gender: Gender.male, attended: true),
          member('p2', studyYearId: 1, gender: Gender.male, attended: true),
          member('p3', studyYearId: 1, gender: Gender.male, attended: true),
          member('p4', studyYearId: 1, gender: Gender.male),
        ],
      );

      final rate = subject.classAttendanceRates.single;
      expect(rate.attendedCount, 3);
      expect(rate.rosterCount, 4);
      expect(rate.rate, closeTo(3 / 4, 1e-9));
    });

    test('within a study year, boys come first, then girls, then both', () {
      final subject = analysis(
        rosterMembers: [
          for (final gender in [Gender.any, Gender.female, Gender.male])
            member(gender.name, studyYearId: 1, gender: gender),
        ],
      );

      expect(subject.classAttendanceRates.map((c) => c.gender), [
        Gender.male,
        Gender.female,
        Gender.any,
      ]);
    });

    test('a class with roster but no attendance has rate 0', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 1, gender: Gender.male, attended: true),
          member('p2', studyYearId: 1, gender: Gender.male, attended: true),
          member('p3', studyYearId: 2, gender: Gender.female),
          member('p4', studyYearId: 2, gender: Gender.female),
        ],
      );

      final absent = subject.classAttendanceRates.firstWhere(
        (c) => c.studyYearId == 2,
      );
      expect(absent.attendedCount, 0);
      expect(absent.rosterCount, 2);
      expect(absent.rate, 0);
    });
  });

  group('SingleDayMeetingsAttendanceAnalysis top/lowest class', () {
    test('topClass picks the highest rate via maxBy', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 1, gender: Gender.male, attended: true),
          member('p2', studyYearId: 1, gender: Gender.male),
          member('p3', studyYearId: 2, gender: Gender.male, attended: true),
          member('p4', studyYearId: 2, gender: Gender.male, attended: true),
          member('p5', studyYearId: 2, gender: Gender.male, attended: true),
          member('p6', studyYearId: 2, gender: Gender.male),
        ],
      );

      expect(subject.topClass?.studyYearId, 2);
      expect(subject.topClass?.rate, closeTo(3 / 4, 1e-9));
    });

    test('lowestClass picks the lowest rate via minBy', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 1, gender: Gender.male, attended: true),
          member('p2', studyYearId: 1, gender: Gender.male),
          member('p3', studyYearId: 2, gender: Gender.male, attended: true),
          member('p4', studyYearId: 2, gender: Gender.male, attended: true),
        ],
      );

      expect(subject.lowestClass?.studyYearId, 1);
      expect(subject.lowestClass?.rate, closeTo(1 / 2, 1e-9));
    });

    test('topClass keeps the first class on a rate tie', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 1, gender: Gender.male, attended: true),
          member('p2', studyYearId: 1, gender: Gender.male),
          member('p3', studyYearId: 2, gender: Gender.male, attended: true),
          member('p4', studyYearId: 2, gender: Gender.male),
        ],
      );

      expect(subject.topClass?.studyYearId, 1);
    });

    test('lowestClass is null with fewer than two rated classes', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 1, gender: Gender.male, attended: true),
          member('p2', studyYearId: 1, gender: Gender.male),
        ],
      );

      expect(subject.classAttendanceRates, hasLength(1));
      expect(subject.topClass?.studyYearId, 1);
      expect(subject.lowestClass, isNull);
    });
  });

  group('SingleDayMeetingsAttendanceAnalysis class name and colour', () {
    test('matches a class by study year order and gender', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 3, gender: Gender.male, attended: true),
          member('p2', studyYearId: 3, gender: Gender.male),
        ],
        classes: [
          class$(
            name: 'أولى إعدادي بنين',
            color: const Color(0xFF112233),
            studyYearOrder: 3,
            serviceGender: Gender.male,
          ),
        ],
      );

      final rate = subject.classAttendanceRates.single;
      expect(rate.className, 'أولى إعدادي بنين');
      expect(rate.classColor, const Color(0xFF112233));
      expect(rate.displayName, 'أولى إعدادي بنين');
    });

    test('an exact-match class beats a wildcard class for its slice', () {
      final wildcard = class$(name: 'فصل عام');
      final exact = class$(
        name: 'أولى بنين',
        studyYearOrder: 1,
        serviceGender: Gender.male,
      );
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 1, gender: Gender.male, attended: true),
          member('p2', studyYearId: 2, gender: Gender.female, attended: true),
        ],
        // Wildcard first: list order must not let it steal the graded slice.
        classes: [wildcard, exact],
      );

      expect(
        subject.classAttendanceRates.map((c) => (c.studyYearId, c.className)),
        [(1, 'أولى بنين'), (2, 'فصل عام')],
      );
    });

    test('a class serving any gender matches either gender slice', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 4, gender: Gender.male, attended: true),
        ],
        classes: [
          class$(name: 'مختلط', studyYearOrder: 4),
        ],
      );

      expect(subject.classAttendanceRates.single.className, 'مختلط');
    });

    test('a range class names every slice its study years cover', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 3, gender: Gender.male, attended: true),
          member('p2', studyYearId: 4, gender: Gender.female, attended: true),
          member('p3', studyYearId: 5, gender: Gender.male, attended: true),
        ],
        classes: [
          class$(name: 'كشافة', studyYearOrder: 3, studyYearToOrder: 4),
        ],
      );

      expect(
        subject.classAttendanceRates.map((c) => (c.studyYearId, c.className)),
        [(3, 'كشافة'), (4, 'كشافة'), (5, null)],
      );
    });

    test(
      'a slice covered by a single-year and a range class counts toward both',
      () {
        final subject = analysis(
          rosterMembers: [
            member('p1', studyYearId: 3, gender: Gender.male, attended: true),
            member('p2', studyYearId: 4, gender: Gender.male, attended: true),
          ],
          classes: [
            class$(name: 'كشافة', studyYearOrder: 3, studyYearToOrder: 4),
            class$(name: 'ثالثة', studyYearOrder: 3),
          ],
        );

        expect(
          subject.classAttendanceRates.map((c) => (c.studyYearId, c.className)),
          [(3, 'ثالثة'), (3, 'كشافة'), (4, 'كشافة')],
        );
      },
    );

    test("every class covering a slice shows that slice's attendance", () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 3, gender: Gender.male, attended: true),
          member('p2', studyYearId: 3, gender: Gender.male),
        ],
        classes: [
          class$(name: 'كشافة', studyYearOrder: 3, studyYearToOrder: 4),
          class$(name: 'ثالثة', studyYearOrder: 3),
        ],
      );

      expect(
        subject.classAttendanceRates.map((c) => (c.className, c.rate)),
        [('ثالثة', 0.5), ('كشافة', 0.5)],
      );
    });

    test('a person in a slice two classes cover is counted once overall', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 3, gender: Gender.male, attended: true),
          member('p2', studyYearId: 3, gender: Gender.male),
        ],
        classes: [
          class$(name: 'كشافة', studyYearOrder: 3, studyYearToOrder: 4),
          class$(name: 'ثالثة', studyYearOrder: 3),
        ],
      );

      expect(
        (
          subject.rosterSize,
          subject.attendedPersonsCount,
          subject.overallAttendanceRate,
        ),
        (2, 1, 0.5),
      );
    });

    test('a boys range class leaves girls in its study years unnamed', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 3, gender: Gender.male, attended: true),
          member('p2', studyYearId: 4, gender: Gender.female, attended: true),
        ],
        classes: [
          class$(
            name: 'كشافة بنين',
            studyYearOrder: 3,
            studyYearToOrder: 4,
            serviceGender: Gender.male,
          ),
        ],
      );

      expect(
        subject.classAttendanceRates.map((c) => (c.studyYearId, c.className)),
        [(3, 'كشافة بنين'), (4, null)],
      );
    });

    test('a graded range class keeps its slices from a general class', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 3, gender: Gender.male, attended: true),
          member('p2', studyYearId: 5, gender: Gender.male, attended: true),
        ],
        classes: [
          class$(name: 'فصل عام'),
          class$(name: 'كشافة', studyYearOrder: 3, studyYearToOrder: 4),
        ],
      );

      expect(
        subject.classAttendanceRates.map((c) => (c.studyYearId, c.className)),
        [(3, 'كشافة'), (5, 'فصل عام')],
      );
    });

    test('falls back to grade/gender label when no class matches', () {
      final subject = analysis(
        rosterMembers: [
          member(
            'p1',
            studyYearId: 1,
            gender: Gender.male,
            studyYearName: 'أولى',
            attended: true,
          ),
        ],
      );

      final rate = subject.classAttendanceRates.single;
      expect(rate.className, isNull);
      expect(rate.displayName, 'أولى - بنين');
    });
  });
}
