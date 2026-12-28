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

  const meeting = Meeting(
    id: 'meeting',
    name: 'مدارس الأحد',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
  );

  setUpAll(() => initializeDateFormatting('ar'));

  String formatArabicDate(DateTime day) =>
      DateFormat('yyyy/M/d', 'ar').format(day);

  AttendanceKpiTile readAttendanceKpiTile(WidgetTester tester, Key key) =>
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
                meeting: meeting,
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

      final attendanceRate = readAttendanceKpiTile(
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

      final absenceStreak = readAttendanceKpiTile(
        tester,
        PersonMeetingAttendanceCardKeys.absenceStreak,
      );
      expect(absenceStreak.value, '2');
      expect(absenceStreak.caption, contains(formatArabicDate(thirdFriday)));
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

      final attendanceStreak = readAttendanceKpiTile(
        tester,
        PersonMeetingAttendanceCardKeys.attendanceStreak,
      );
      expect(attendanceStreak.value, '2');
      expect(
        attendanceStreak.caption,
        stringContainsInOrder([
          formatArabicDate(thirdFriday),
          formatArabicDate(fourthFriday),
        ]),
      );
      expect(
        find.byKey(PersonMeetingAttendanceCardKeys.absenceStreak),
        findsNothing,
      );
    },
  );

  testWidgets(
    "the meeting's stripe runs down the whole card, from the attendance rate "
    'to the calendar',
    (tester) async {
      await pumpCardOf(
        tester,
        heldDays: [firstFriday, secondFriday],
        attendedDays: {firstFriday},
      );

      final stripe = tester.getRect(
        find.byKey(MeetingColorStripeKeys.selfFor(meeting.id)),
      );
      final attendanceRate = tester.getRect(
        find.byKey(PersonMeetingAttendanceCardKeys.attendanceRate),
      );
      final calendar = tester.getRect(
        find.byType(PersonMeetingAttendanceCalendar),
      );

      expect(stripe.top, lessThanOrEqualTo(attendanceRate.top));
      expect(stripe.bottom, greaterThanOrEqualTo(calendar.bottom));
    },
  );
}
