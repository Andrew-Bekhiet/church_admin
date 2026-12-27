import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class AnalysisMeetingColorsHarness {
  final WidgetTester tester;

  const AnalysisMeetingColorsHarness(this.tester);

  MeetingAttendanceSummary makeOneDaySummary(
    Meeting meeting, {
    required DateTime day,
  }) => MeetingAttendanceSummary(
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

  Future<void> pumpView(Widget view) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: view)),
    ),
  );

  Finder findStripeOf(Meeting meeting) =>
      find.byKey(MeetingColorStripeKeys.selfFor(meeting.id));

  Color? readStripeWidgetColorOf(Meeting meeting) =>
      tester.widget<MeetingColorStripe>(findStripeOf(meeting)).color;
}
