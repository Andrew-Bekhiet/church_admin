import 'package:church_admin/church_admin.dart';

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
