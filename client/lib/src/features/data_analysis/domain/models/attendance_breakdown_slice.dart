import 'dart:ui' show Color;

import 'package:church_admin/church_admin.dart';

class AttendanceBreakdownSlice {
  final AttendanceCounts counts;
  final Color color;

  const AttendanceBreakdownSlice({required this.counts, required this.color});
}
