import 'package:church_admin/src/features/data_analysis/data/models/meeting_day.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_trend_chart.dart';
import 'package:material_ui/material_ui.dart';

class MeetingAttendanceTrendChart extends StatelessWidget {
  final List<MeetingDay> days;
  final Color? color;

  const MeetingAttendanceTrendChart({
    required this.days,
    this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) => AttendanceTrendChart(
    points: [for (final day in days) (day.day, day.totalCount)],
    color: color,
  );
}
