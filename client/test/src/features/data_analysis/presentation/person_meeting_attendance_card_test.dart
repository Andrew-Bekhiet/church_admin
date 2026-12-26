import 'package:church_admin/church_admin.dart';
// table_calendar's month arrows need the framework's own Material above them
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as framework show Material;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final firstFriday = DateTime(2026, 7, 3);
  final secondFriday = DateTime(2026, 7, 10);
  final thirdFriday = DateTime(2026, 7, 17);
  final fourthFriday = DateTime(2026, 7, 24);

  setUpAll(() => initializeDateFormatting('ar'));

  String inArabic(DateTime day) => DateFormat('yyyy/M/d', 'ar').format(day);

  AttendanceKpiTile tileFor(WidgetTester tester, Key key) =>
      tester.widget<AttendanceKpiTile>(find.byKey(key));

  Future<void> pumpCardOf(
    WidgetTester tester, {
    required Set<DateTime> attendedDays,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: framework.Material(
          child: SingleChildScrollView(
            child: PersonMeetingAttendanceCard(
              personId: 'person',
              range: DateTimeRange(start: firstFriday, end: fourthFriday),
              analysis: PersonMeetingAttendanceAnalysis(
                personId: 'person',
                meeting: const Meeting(
                  id: 'meeting',
                  name: 'مدارس الأحد',
                  audience: MeetingAudience.onlyPersons,
                  isArchived: false,
                ),
                asServant: false,
                heldDays: [
                  firstFriday,
                  secondFriday,
                  thirdFriday,
                  fourthFriday,
                ],
                attendedDays: attendedDays,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'a person who missed the latest meetings sees since when',
    (tester) async {
      await pumpCardOf(tester, attendedDays: {firstFriday, secondFriday});

      final rate = tileFor(
        tester,
        PersonMeetingAttendanceCardKeys.attendanceRate,
      );
      final absence = tileFor(
        tester,
        PersonMeetingAttendanceCardKeys.absenceStreak,
      );
      expect(rate.value, '50%');
      expect(absence.value, '2');
      expect(absence.caption, contains(inArabic(thirdFriday)));
      expect(
        find.byKey(PersonMeetingAttendanceCardKeys.attendanceStreak),
        findsNothing,
      );
    },
  );

  testWidgets(
    'a person who came to the latest meetings sees their current run',
    (tester) async {
      await pumpCardOf(
        tester,
        attendedDays: {firstFriday, thirdFriday, fourthFriday},
      );

      final rate = tileFor(
        tester,
        PersonMeetingAttendanceCardKeys.attendanceRate,
      );
      final run = tileFor(
        tester,
        PersonMeetingAttendanceCardKeys.attendanceStreak,
      );
      expect(rate.value, '75%');
      expect(run.value, '2');
      expect(
        run.caption,
        stringContainsInOrder([inArabic(thirdFriday), inArabic(fourthFriday)]),
      );
      expect(
        find.byKey(PersonMeetingAttendanceCardKeys.absenceStreak),
        findsNothing,
      );
    },
  );
}
