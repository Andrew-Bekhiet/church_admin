import 'dart:ui' show Color;

import 'package:church_admin/src/features/data_analysis/domain/models/attendance_counts.dart';

class AttendanceBreakdownSlice {
  final AttendanceCounts counts;
  final Color color;

  const AttendanceBreakdownSlice({required this.counts, required this.color});
}
