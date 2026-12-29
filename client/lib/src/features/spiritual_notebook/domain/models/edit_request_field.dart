import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// A field a person may ask to change from the makhdoum app.
@coreEnum
enum EditRequestField {
  name('name'),
  birthDate('birth_date'),
  gender('gender'),
  studyYear('study_year'),
  phone('phone'),
  fatherPhone('father_phone'),
  motherPhone('mother_phone');

  final String wireName;

  /// Whether the Core keeps no value of Church Admin's for this field, so
  /// its `current` is null and Church Admin's own record is the one to show.
  bool get isHeldOnlyByChurchAdmin => switch (this) {
    phone || fatherPhone || motherPhone => true,
    name || birthDate || gender || studyYear => false,
  };

  const EditRequestField(this.wireName);
}
