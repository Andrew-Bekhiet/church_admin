import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

final _day = DateTime(2026, 7, 12);

MeetingAttendanceSummary _makeOneDaySummary(Meeting meeting) =>
    MeetingAttendanceSummary(
      meeting: meeting,
      demographics: [
        MeetingDayDemographicCounts(
          day: _day,
          personsCount: 1,
          servantsCount: 0,
          totalCount: 1,
        ),
      ],
    );

Future<void> _pumpView(WidgetTester tester, Widget view) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(body: SingleChildScrollView(child: view)),
  ),
);

Finder _findStripeOf(Meeting meeting) =>
    find.byKey(MeetingColorStripeKeys.selfFor(meeting.id));

Color? _readStripeColorOf(Meeting meeting, WidgetTester tester) =>
    tester.widget<MeetingColorStripe>(_findStripeOf(meeting)).color;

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
  setUpAll(() => initializeDateFormatting('ar'));

  testWidgets(
    'the attendance of one day marks each meeting with its own color, and a '
    'meeting without a color with none',
    (tester) async {
      await _pumpView(
        tester,
        SingleDayAttendanceView(
          analysis: SingleDayMeetingsAttendanceAnalysis(
            title: 'خدمة',
            rosterMembers: const [],
            meetings: [
              _makeOneDaySummary(blueMeeting),
              _makeOneDaySummary(colorlessMeeting),
            ],
          ),
        ),
      );

      expect(
        [
          for (final meeting in [blueMeeting, colorlessMeeting])
            _readStripeColorOf(meeting, tester),
        ],
        [blueMeeting.color, null],
      );
    },
  );

  testWidgets(
    'the attendance over a range marks each meeting with its own color, and a '
    'meeting without a color with none',
    (tester) async {
      await _pumpView(
        tester,
        MeetingsAttendanceView(
          analysis: MeetingsAttendanceAnalysis(
            title: 'خدمة',
            meetings: [
              _makeOneDaySummary(blueMeeting),
              _makeOneDaySummary(colorlessMeeting),
            ],
          ),
        ),
      );

      expect(
        [
          for (final meeting in [blueMeeting, colorlessMeeting])
            _readStripeColorOf(meeting, tester),
        ],
        [blueMeeting.color, null],
      );
    },
  );

  testWidgets(
    "a meeting's stripe runs down its whole section over a range, open or "
    'closed',
    (tester) async {
      await _pumpView(
        tester,
        MeetingsAttendanceView(
          analysis: MeetingsAttendanceAnalysis(
            title: 'خدمة',
            meetings: [
              _makeOneDaySummary(blueMeeting),
              _makeOneDaySummary(colorlessMeeting),
            ],
          ),
        ),
      );
      final stripe = _findStripeOf(blueMeeting);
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
      await _pumpView(
        tester,
        PersonAttendanceAnalysisView(
          personId: 'person',
          range: DateTimeRange(start: DateTime(2026, 7), end: _day),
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
            _readStripeColorOf(meeting, tester),
        ],
        [blueMeeting.color, null],
      );
    },
  );
}
