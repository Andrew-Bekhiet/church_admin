import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';

extension EditRequestFieldInWords on EditRequestField {
  /// [raw] as the servant reads it; null when there is no value.
  String? valueIn(Translations texts, Object? raw) => switch ((this, raw)) {
    (_, null) => null,
    (EditRequestField.gender, 'male') => texts.entityKit.gender(
      gender: Gender.male,
    ),
    (EditRequestField.gender, 'female') => texts.entityKit.gender(
      gender: Gender.female,
    ),
    (EditRequestField.studyYear, final num year) =>
      NotebookItemCatalog.studyYearLabel(texts, year.toInt()),
    (EditRequestField.birthDate, final value) =>
      value.toString().leftToRightDate,
    (
      EditRequestField.phone ||
          EditRequestField.fatherPhone ||
          EditRequestField.motherPhone,
      final value,
    ) =>
      value.toString().leftToRightWithArabicDigits,
    (_, final value) => value.toString(),
  };
}
