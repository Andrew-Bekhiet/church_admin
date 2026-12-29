import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/attendance/presentation/utils/several_served_study_years.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('the served study years on a row of the roster', () {
    final studyYears = [
      for (int order = 1; order <= 11; order++)
        StudyYear(order: order, name: 'سنة رقم $order'),
    ];

    MeetingRosterEntry servantOf(Iterable<StudyYear> servedStudyYears) =>
        MeetingRosterEntry(
          asServant: true,
          person: Person(id: 's1', name: 'مارينا'),
          attendanceRecord: null,
          personAttendanceAnalysis: null,
          servedStudyYears: servedStudyYears.toList(),
        );

    test('are not mentioned for a servant of one', () {
      final servant = servantOf(studyYears.take(1));

      expect(
        servant.severalServedStudyYearsIn(t, listedUnder: studyYears.first),
        isNull,
      );
    });

    test('name the other of two', () {
      final servant = servantOf(studyYears.take(2));

      expect(
        servant.severalServedStudyYearsIn(t, listedUnder: studyYears.first),
        'أيضًا في ${studyYears[1].name}',
      );
      expect(
        servant.severalServedStudyYearsIn(t, listedUnder: studyYears[1]),
        'أيضًا في ${studyYears.first.name}',
      );
    });

    test('are counted as «سنوات» up to ten', () {
      for (final (count, label) in [
        (3, 'يخدم ٣ سنوات'),
        (10, 'يخدم ١٠ سنوات'),
      ]) {
        expect(
          servantOf(
            studyYears.take(count),
          ).severalServedStudyYearsIn(t, listedUnder: studyYears.first),
          label,
        );
      }
    });

    test('are counted as «سنة» from eleven', () {
      expect(
        servantOf(
          studyYears,
        ).severalServedStudyYearsIn(t, listedUnder: studyYears.first),
        'يخدم ١١ سنة',
      );
    });
  });
}
