import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'analysis_meeting_colors_harness.dart';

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

  testWidgets(
    'the attendance of one day marks each meeting with its own color, and a '
    'meeting without a color with none',
    (tester) async {
      final harness = AnalysisMeetingColorsHarness(tester);
      await harness.pumpView(
        SingleDayAttendanceView(
          analysis: SingleDayMeetingsAttendanceAnalysis(
            title: 'خدمة',
            rosterMembers: const [],
            meetings: [
              harness.makeOneDaySummary(
                blueMeeting,
                day: day,
              ),
              harness.makeOneDaySummary(
                colorlessMeeting,
                day: day,
              ),
            ],
          ),
        ),
      );

      expect(
        [
          for (final meeting in [blueMeeting, colorlessMeeting])
            harness.readStripeWidgetColorOf(meeting),
        ],
        [blueMeeting.color, null],
      );
    },
  );

  testWidgets(
    'the attendance over a range marks each meeting with its own color, and a '
    'meeting without a color with none',
    (tester) async {
      final harness = AnalysisMeetingColorsHarness(tester);
      await harness.pumpView(
        MeetingsAttendanceView(
          analysis: MeetingsAttendanceAnalysis(
            title: 'خدمة',
            meetings: [
              harness.makeOneDaySummary(
                blueMeeting,
                day: day,
              ),
              harness.makeOneDaySummary(
                colorlessMeeting,
                day: day,
              ),
            ],
          ),
        ),
      );

      expect(
        [
          for (final meeting in [blueMeeting, colorlessMeeting])
            harness.readStripeWidgetColorOf(meeting),
        ],
        [blueMeeting.color, null],
      );
    },
  );

  testWidgets(
    "a meeting's stripe runs down its whole section over a range, open or "
    'closed',
    (tester) async {
      final harness = AnalysisMeetingColorsHarness(tester);
      await harness.pumpView(
        MeetingsAttendanceView(
          analysis: MeetingsAttendanceAnalysis(
            title: 'خدمة',
            meetings: [
              harness.makeOneDaySummary(
                blueMeeting,
                day: day,
              ),
              harness.makeOneDaySummary(
                colorlessMeeting,
                day: day,
              ),
            ],
          ),
        ),
      );
      final stripe = harness.findStripeOf(blueMeeting);
      final name = find.byKey(MeetingBreakdownTileKeys.nameFor(blueMeeting.id));
      final trendChart = find.byKey(
        MeetingBreakdownTileKeys.trendChartFor(blueMeeting.id),
      );

      final openStripe = tester.getRect(stripe);
      expect(openStripe.top, lessThanOrEqualTo(tester.getRect(name).top));
      expect(
        openStripe.bottom,
        greaterThanOrEqualTo(tester.getRect(trendChart).bottom),
      );

      await tester.tap(name);
      await tester.pumpAndSettle();

      expect(trendChart, findsNothing);
      final closedStripe = tester.getRect(stripe);
      expect(closedStripe.top, lessThanOrEqualTo(tester.getRect(name).top));
      expect(
        closedStripe.bottom,
        greaterThanOrEqualTo(tester.getRect(name).bottom),
      );
    },
  );

  testWidgets(
    'the attendance of a person marks each meeting with its own color, and a '
    'meeting without a color with none',
    (tester) async {
      final harness = AnalysisMeetingColorsHarness(tester);
      await harness.pumpView(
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

      expect(
        [
          for (final meeting in [blueMeeting, colorlessMeeting])
            harness.readStripeWidgetColorOf(meeting),
        ],
        [blueMeeting.color, null],
      );
    },
  );
}
