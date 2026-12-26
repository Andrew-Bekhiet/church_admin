import 'dart:ui' show Color;

import 'package:church_admin/church_admin.dart';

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

  String get displayName {
    if (className case final name? when name.isNotEmpty) return name;

    return _gradeGenderLabel;
  }

  String get _gradeGenderLabel {
    final genderLabel = switch (gender) {
      Gender.any => null,
      Gender.male || Gender.female => gender.groupLabel,
    };

    final parts = [studyYearName, genderLabel].nonNulls;

    return parts.isEmpty ? 'غير محدد' : parts.join(' - ');
  }

  const ClassAttendanceRate({
    required this.studyYearId,
    required this.studyYearName,
    required this.gender,
    required this.counts,
    this.className,
    this.classColor,
  });
}
