import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_color_stripe.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_calendar_header.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_kpi_tile.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/person_meeting_attendance_calendar.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/person_meeting_attendance_card.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../material_ui_test_app.dart';
import '../../../shown_texts.dart';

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
    DateTime? firstDayInRange,
  }) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: SingleChildScrollView(
          child: PersonMeetingAttendanceCard(
            personId: 'person',
            range: DateTimeRange(
              start: firstDayInRange ?? firstFriday,
              end: fourthFriday,
            ),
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

  testWidgets('the arrows of the calendar show the month before and after', (
    tester,
  ) async {
    await pumpCardOf(
      tester,
      firstDayInRange: DateTime(2026, 6),
      heldDays: [firstFriday],
      attendedDays: {firstFriday},
    );
    final month = find.byKey(AttendanceCalendarHeaderKeys.month);

    Future<void> tapArrow(Key arrow) async {
      await tester.ensureVisible(find.byKey(arrow));
      await tester.tap(find.byKey(arrow));
      await tester.pumpAndSettle();
    }

    await tapArrow(AttendanceCalendarHeaderKeys.previousMonth);
    expect(tester.textIn(month), contains('يونيو'));

    await tapArrow(AttendanceCalendarHeaderKeys.nextMonth);
    expect(tester.textIn(month), contains('يوليو'));
  });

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
