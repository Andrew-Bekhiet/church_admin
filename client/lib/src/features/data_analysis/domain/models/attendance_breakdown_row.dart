import 'dart:ui' show Color;

import 'package:church_admin/church_admin.dart';

class AttendanceBreakdownRow {
  final String name;
  final AttendanceCounts counts;

  /// Null when the row has no colour of its own.
  final Color? color;

  final String? countsByGenderLabel;

  const AttendanceBreakdownRow({
    required this.name,
    required this.counts,
    this.color,
    this.countsByGenderLabel,
  });
}
