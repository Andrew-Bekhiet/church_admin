import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/data_entry/domain/models/gender.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// A field a person may ask to change from the makhdoum app.
@coreEnum
enum EditRequestField {
  name('name', 'الاسم'),
  birthDate('birth_date', 'تاريخ الميلاد'),
  gender('gender', 'النوع'),
  studyYear('study_year', 'السنة الدراسية'),
  phone('phone', 'رقم الموبايل'),
  fatherPhone('father_phone', 'رقم الأب'),
  motherPhone('mother_phone', 'رقم الأم');

  final String wireName;
  final String label;

  /// Whether the Core keeps no value of Church Admin's for this field, so
  /// its `current` is null and Church Admin's own record is the one to show.
  bool get isHeldOnlyByChurchAdmin => switch (this) {
    phone || fatherPhone || motherPhone => true,
    name || birthDate || gender || studyYear => false,
  };

  const EditRequestField(this.wireName, this.label);

  /// [raw] as the servant reads it; null when there is no value.
  String? display(Object? raw) => switch ((this, raw)) {
    (_, null) => null,
    (EditRequestField.gender, 'male') => Gender.male.label,
    (EditRequestField.gender, 'female') => Gender.female.label,
    (EditRequestField.studyYear, final num year) =>
      NotebookItemCatalog.studyYearLabel(year.toInt()),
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
