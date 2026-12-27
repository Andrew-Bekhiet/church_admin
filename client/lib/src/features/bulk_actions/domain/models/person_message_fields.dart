import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';

abstract final class PersonMessageFields {
  static final RegExp _whitespace = RegExp(r'\s+');

  static final FieldMetadata<String> firstName = FieldMetadata<String>(
    parentType: Person,
    name: 'firstName',
    label: t.bulkActions.messageFields.firstName,
    getValue: (person) =>
        person is Person ? person.name.trim().split(_whitespace).first : null,
  );
}
