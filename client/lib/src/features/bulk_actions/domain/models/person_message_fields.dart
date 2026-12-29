import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';

abstract final class PersonMessageFields {
  static final RegExp _whitespace = RegExp(r'\s+');

  static final FieldMetadata<String> firstName = FieldMetadata<String>(
    parentType: Person,
    name: 'firstName',
    label: 'الاسم الأول',
    getValue: (person) =>
        person is Person ? person.name.trim().split(_whitespace).first : null,
  );
}
