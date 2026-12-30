import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_breakdown_row.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_counts.dart';

/// The attendance of one audience on a single day. A servant of several study
/// years is in a row for each, and once in [counts].
class AttendanceBreakdown {
  final AttendanceRosterAudienceView audience;
  final AttendanceCounts counts;
  final List<AttendanceBreakdownRow> rows;

  const AttendanceBreakdown({
    required this.audience,
    required this.counts,
    required this.rows,
  });
}
