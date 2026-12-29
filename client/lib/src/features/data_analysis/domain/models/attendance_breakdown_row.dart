import 'dart:ui' show Color;

import 'package:church_admin/src/features/attendance/domain/models/whole_scope.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_counts.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/class_attendance_rate.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/study_year_servants_attendance.dart';

sealed class AttendanceBreakdownRow {
  AttendanceCounts get counts;

  /// Null when the row has no colour of its own.
  Color? get color;

  const AttendanceBreakdownRow();
}

class ClassAttendanceRow extends AttendanceBreakdownRow {
  final ClassAttendanceRate classAttendance;

  @override
  AttendanceCounts get counts => classAttendance.counts;

  @override
  Color? get color => classAttendance.classColor;

  const ClassAttendanceRow(this.classAttendance);
}

class ServantsAttendanceRow extends AttendanceBreakdownRow {
  final StudyYearServantsAttendance servantsAttendance;

  /// What the servants of no single study year serve.
  final WholeScope wholeScope;

  @override
  AttendanceCounts get counts => servantsAttendance.counts;

  @override
  Color? get color => null;

  const ServantsAttendanceRow(
    this.servantsAttendance, {
    required this.wholeScope,
  });
}
