import 'package:church_admin/church_admin.dart';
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
    required List<DateTime> heldDays,
    required Set<DateTime> attendedDays,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        // The bridge the app itself puts above its screens
        // ignore: deprecated_member_use
        builder: (context, child) => MaterialUiCompatibilityBridge(
          child: child ?? const SizedBox.shrink(),
        ),
        home: Scaffold(
          body: SingleChildScrollView(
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
                heldDays: heldDays,
                attendedDays: attendedDays,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'the attendance rate is the share of the held days the person came to',
    (tester) async {
      await pumpCardOf(
        tester,
        heldDays: [firstFriday, secondFriday, thirdFriday, fourthFriday],
        attendedDays: {firstFriday, thirdFriday, fourthFriday},
      );

      final attendanceRate = tileFor(
        tester,
        PersonMeetingAttendanceCardKeys.attendanceRate,
      );
      expect(attendanceRate.value, '75%');
    },
  );

  testWidgets(
    'a person who missed the latest meetings sees since when',
    (tester) async {
      await pumpCardOf(
        tester,
        heldDays: [firstFriday, secondFriday, thirdFriday, fourthFriday],
        attendedDays: {firstFriday, secondFriday},
      );

      final absenceStreak = tileFor(
        tester,
        PersonMeetingAttendanceCardKeys.absenceStreak,
      );
      expect(absenceStreak.value, '2');
      expect(absenceStreak.caption, contains(inArabic(thirdFriday)));
      expect(
        find.byKey(PersonMeetingAttendanceCardKeys.attendanceStreak),
        findsNothing,
      );
    },
  );

  testWidgets(
    'a person who came to the latest meetings sees their current attendance streak',
    (tester) async {
      await pumpCardOf(
        tester,
        heldDays: [firstFriday, secondFriday, thirdFriday, fourthFriday],
        attendedDays: {firstFriday, thirdFriday, fourthFriday},
      );

      final attendanceStreak = tileFor(
        tester,
        PersonMeetingAttendanceCardKeys.attendanceStreak,
      );
      expect(attendanceStreak.value, '2');
      expect(
        attendanceStreak.caption,
        stringContainsInOrder([inArabic(thirdFriday), inArabic(fourthFriday)]),
      );
      expect(
        find.byKey(PersonMeetingAttendanceCardKeys.absenceStreak),
        findsNothing,
      );
    },
  );
}
