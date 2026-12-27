import 'dart:ui' show Color;

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';

/// Attendance for one class (study year + gender) on a single day: how many of
/// its roster members attended, and the resulting rate.
///
/// When a matching class was resolved, [className] and [classColor] carry its
/// real name and colour; otherwise the class is described by its study year and
/// gender.
class ClassAttendanceRate {
  static const int percentScale = 100;

  static String formatRate(double? rate) =>
      rate == null ? '—' : '${(rate * percentScale).toStringAsFixed(0)}%';

  final int? studyYearId;
  final String? studyYearName;
  final Gender gender;
  final int attendedCount;
  final int rosterCount;
  final String? className;
  final Color? classColor;

  /// Null when [rosterCount] is zero (an attendee whose class has no roster
  /// member — the division is undefined rather than 100%).
  double? get rate => rosterCount == 0 ? null : attendedCount / rosterCount;

  String get displayName {
    if (className case final name? when name.isNotEmpty) return name;

    return _gradeGenderLabel;
  }

  String get ratePercentLabel => formatRate(rate);

  String get _gradeGenderLabel {
    final genderLabel = switch (gender) {
      Gender.any => null,
      Gender.male || Gender.female => gender.groupLabel,
    };

    final parts = [studyYearName, genderLabel].nonNulls;

    return parts.isEmpty
        ? t.dataAnalysis.classes.unspecified
        : parts.join(' - ');
  }

  const ClassAttendanceRate({
    required this.studyYearId,
    required this.studyYearName,
    required this.gender,
    required this.attendedCount,
    required this.rosterCount,
    this.className,
    this.classColor,
  });
}
