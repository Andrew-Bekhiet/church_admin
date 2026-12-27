import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_avatar.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_granularity.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meeting_attendance_summary.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/meeting_attendance_trend_chart.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/meeting_kpis_summary_grid.dart';
import 'package:church_admin/src/features/data_analysis/utils/meeting_day_aggregation.dart';
import 'package:material_ui/material_ui.dart';

class MeetingBreakdownTile extends StatelessWidget {
  final MeetingAttendanceSummary summary;
  final AttendanceGranularity granularity;

  const MeetingBreakdownTile({
    required this.summary,
    required this.granularity,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final rolledDays = summary.days.rollupBy(granularity);

    return ExpansionTile(
      initiallyExpanded: true,
      leading: MeetingAvatar(meeting: summary.meeting, radius: 18),
      title: Text(summary.meeting.name),
      childrenPadding: const EdgeInsets.only(bottom: 8),
      children: [
        MeetingKpisSummaryGrid(
          heldCount: summary.heldCount,
          averageAttendance: summary.averageAttendance,
          peak: rolledDays.peakDayByCount,
          granularity: granularity,
          latestDay: summary.latestDay?.day,
        ),
        const SizedBox(height: 8),
        MeetingAttendanceTrendChart(
          days: rolledDays,
          color: summary.meeting.color,
        ),
      ],
    );
  }
}
