import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';

extension ServicePermissionDescription on AdminOnData {
  String servicePermissionIn(Translations texts) {
    final descriptions = texts.userManagement.servicePermission;
    final gender = texts.entityKit.genderGroup(gender: serviceGender);

    return switch (serviceStudyYearData) {
      null => descriptions.everyStudyYear(gender: serviceGender),
      final studyYear when serviceGender == Gender.any =>
        descriptions.oneStudyYear.any(studyYear: studyYear.name),
      final studyYear => '(${studyYear.name} $gender)',
    };
  }
}
