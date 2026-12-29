import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_color_stripe.dart';
import 'package:church_admin/src/features/data_analysis/data/models/meeting_day_demographic_counts.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meeting_attendance_summary.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../material_ui_test_app.dart';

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
    MaterialUiTestApp(child: SingleChildScrollView(child: view)),
  );

  Finder findStripeOf(Meeting meeting) =>
      find.byKey(MeetingColorStripeKeys.selfFor(meeting.id));

  Color? readStripeWidgetColorOf(Meeting meeting) =>
      tester.widget<MeetingColorStripe>(findStripeOf(meeting)).color;
}
