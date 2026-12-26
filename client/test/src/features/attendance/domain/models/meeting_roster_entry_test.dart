import 'package:church_admin/church_admin.dart';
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
        servant.severalServedStudyYearsLabel(listedUnder: studyYears.first),
        isNull,
      );
    });

    test('name the other of two', () {
      final servant = servantOf(studyYears.take(2));

      expect(
        servant.severalServedStudyYearsLabel(listedUnder: studyYears.first),
        'أيضًا في ${studyYears[1].name}',
      );
      expect(
        servant.severalServedStudyYearsLabel(listedUnder: studyYears[1]),
        'أيضًا في ${studyYears.first.name}',
      );
    });

    test('are counted as «سنوات» up to ten', () {
      for (final (count, label) in [
        (3, 'يخدم 3 سنوات'),
        (10, 'يخدم 10 سنوات'),
      ]) {
        expect(
          servantOf(
            studyYears.take(count),
          ).severalServedStudyYearsLabel(listedUnder: studyYears.first),
          label,
        );
      }
    });

    test('are counted as «سنة» from eleven', () {
      expect(
        servantOf(
          studyYears,
        ).severalServedStudyYearsLabel(listedUnder: studyYears.first),
        'يخدم 11 سنة',
      );
    });
  });
}
