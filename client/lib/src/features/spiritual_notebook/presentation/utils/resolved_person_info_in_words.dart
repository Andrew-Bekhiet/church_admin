import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';

extension ResolvedPersonInfoInWords on ResolvedPersonInfo {
  String initialIn(Translations texts) {
    final trimmed = displayName.trim();

    return trimmed.isEmpty
        ? texts.notebookClass.person.unknownInitial
        : trimmed.substring(0, 1);
  }

  /// What Church Admin holds for [field], as the servant reads it.
  String? churchAdminValueIn(
    Translations texts, {
    required EditRequestField field,
  }) => switch (field) {
    EditRequestField.name => displayName,
    EditRequestField.birthDate => birthDate?.leftToRightDate,
    EditRequestField.gender => switch (gender) {
      final gender? => texts.entityKit.gender(gender: gender),
      null => null,
    },
    EditRequestField.studyYear => studyYearName,
    EditRequestField.phone => phone?.leftToRightWithArabicDigits,
    EditRequestField.fatherPhone || EditRequestField.motherPhone =>
      familyPhones.isEmpty
          ? null
          : familyPhones
                .map(
                  (family) =>
                      '${family.role.name}: '
                      '${family.contact.phone.leftToRightWithArabicDigits}',
                )
                .join(texts.notebook.listSeparator),
  };
}
