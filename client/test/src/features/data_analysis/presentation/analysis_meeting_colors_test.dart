import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const blueMeeting = Meeting(
    id: 'blue-meeting',
    name: 'مدارس الأحد',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
    color: Color(0xFF1E88E5),
  );
  const colorlessMeeting = Meeting(
    id: 'colorless-meeting',
    name: 'اجتماع الخدام',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
  );
  final day = DateTime(2026, 7, 12);

  setUpAll(() => initializeDateFormatting('ar'));

  MeetingAttendanceSummary summaryOf(Meeting meeting) =>
      MeetingAttendanceSummary(
        meeting: meeting,
        demographics: [
          MeetingDayDemographicCounts(
            day: day,
            personsCount: 1,
            servantsCount: 0,
            totalCount: 1,
          ),
        ],
      );

  Future<void> pumpView(WidgetTester tester, Widget view) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: view)),
    ),
  );

  List<Color?> stripeColors(WidgetTester tester) => [
    for (final stripe in tester.widgetList<MeetingColorStripe>(
      find.byType(MeetingColorStripe),
    ))
      stripe.color,
  ];

  testWidgets(
    'the attendance of one day marks each meeting with its own color, and a '
    'meeting without a color with none',
    (tester) async {
      await pumpView(
        tester,
        SingleDayAttendanceView(
          analysis: SingleDayMeetingsAttendanceAnalysis(
            title: 'خدمة',
            rosterMembers: const [],
            meetings: [summaryOf(blueMeeting), summaryOf(colorlessMeeting)],
          ),
        ),
      );

      expect(stripeColors(tester), [blueMeeting.color, null]);
    },
  );

  testWidgets(
    'the attendance over a range marks each meeting with its own color, and a '
    'meeting without a color with none',
    (tester) async {
      await pumpView(
        tester,
        MeetingsAttendanceView(
          analysis: MeetingsAttendanceAnalysis(
            title: 'خدمة',
            meetings: [summaryOf(blueMeeting), summaryOf(colorlessMeeting)],
          ),
        ),
      );

      expect(stripeColors(tester), [blueMeeting.color, null]);
    },
  );

  testWidgets(
    "a meeting's stripe runs down its whole section over a range",
    (tester) async {
      await pumpView(
        tester,
        MeetingsAttendanceView(
          analysis: MeetingsAttendanceAnalysis(
            title: 'خدمة',
            meetings: [summaryOf(blueMeeting), summaryOf(colorlessMeeting)],
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(MeetingColorStripe),
          matching: find.byType(MeetingAttendanceTrendChart),
        ),
        findsNWidgets(2),
      );
    },
  );

  testWidgets(
    'the attendance of a person marks each meeting with its own color, and a '
    'meeting without a color with none',
    (tester) async {
      await pumpView(
        tester,
        PersonAttendanceAnalysisView(
          personId: 'person',
          range: DateTimeRange(start: DateTime(2026, 7), end: day),
          analyses: [
            for (final meeting in [blueMeeting, colorlessMeeting])
              PersonMeetingAttendanceAnalysis(
                personId: 'person',
                meeting: meeting,
                asServant: false,
                heldDays: const [],
                attendedDays: const {},
              ),
          ],
        ),
      );

      expect(stripeColors(tester), [blueMeeting.color, null]);
    },
  );
}
