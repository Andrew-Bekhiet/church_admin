import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/domain/models/whole_scope.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meeting_attendance_summary.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_roster_member.dart';
import 'package:church_admin/src/features/data_analysis/presentation/utils/class_attendance_rate_name.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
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
  }) => SingleDayMeetingsAttendanceAnalysis(
    title: 'خدمة',
    wholeScope: WholeScope.service,
    rosterMembers: rosterMembers,
    classes: classes,
    meetings: [
      MeetingAttendanceSummary(
        meeting: meeting('m1', 'اجتماع'),
        days: const [],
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

      expect(subject.counts.expected, 2);
      expect(subject.counts.attended, 1);
      expect(subject.counts.rate, closeTo(1 / 2, 1e-9));
    });

    test('a person is counted attended when any of their rows attended', () {
      final subject = analysis(
        rosterMembers: [
          member('p1', studyYearId: 1),
          member('p1', studyYearId: 1, attended: true),
        ],
      );

      expect(subject.counts.attended, 1);
    });

    test('the rate of a day is unknown when the roster is empty', () {
      final subject = analysis(rosterMembers: []);

      expect(subject.counts.expected, 0);
      expect(subject.counts.rate, isNull);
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
      expect(rate.counts.attended, 3);
      expect(rate.counts.expected, 4);
      expect(rate.counts.rate, closeTo(3 / 4, 1e-9));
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
      expect(absent.counts.attended, 0);
      expect(absent.counts.expected, 2);
      expect(absent.counts.rate, 0);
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
      expect(subject.topClass?.counts.rate, closeTo(3 / 4, 1e-9));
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
      expect(subject.lowestClass?.counts.rate, closeTo(1 / 2, 1e-9));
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
      expect(
        rate.displayNameIn(AppLocale.arEg.buildSync()),
        'أولى إعدادي بنين',
      );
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
        subject.classAttendanceRates.map((c) => (c.className, c.counts.rate)),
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
          subject.counts.expected,
          subject.counts.attended,
          subject.counts.rate,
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
      expect(rate.displayNameIn(AppLocale.arEg.buildSync()), 'أولى - بنين');
    });
  });
}
