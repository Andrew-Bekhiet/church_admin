import 'dart:ui' show Color;

import 'package:church_admin/src/features/data_analysis/domain/models/attendance_counts.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';

/// Attendance for one class (study year + gender) on a single day: how many of
/// its roster members attended, and the resulting rate.
///
/// When a matching class was resolved, [className] and [classColor] carry its
/// real name and colour; otherwise the class is described by its study year and
/// gender.
class ClassAttendanceRate {
  final int? studyYearId;
  final String? studyYearName;
  final Gender gender;
  final AttendanceCounts counts;
  final String? className;
  final Color? classColor;

  const ClassAttendanceRate({
    required this.studyYearId,
    required this.studyYearName,
    required this.gender,
    required this.counts,
    this.className,
    this.classColor,
  });
}
