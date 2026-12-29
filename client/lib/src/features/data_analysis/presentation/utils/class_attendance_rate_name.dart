import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/class_attendance_rate.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';

extension ClassAttendanceRateName on ClassAttendanceRate {
  String displayNameIn(Translations texts) {
    if (className case final name? when name.isNotEmpty) return name;

    final studyYearAndGender = [
      ?studyYearName,
      if (gender != Gender.any) texts.entityKit.genderGroup(gender: gender),
    ];

    return studyYearAndGender.isEmpty
        ? texts.dataAnalysis.classes.unspecified
        : studyYearAndGender.join(' - ');
  }
}
