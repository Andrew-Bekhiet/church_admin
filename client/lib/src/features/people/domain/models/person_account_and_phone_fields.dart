import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/phone_search_field_metadata.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';

mixin PersonAccountAndPhoneFields {
  FieldMetadata<String> get uid => FieldMetadata<String>(
    parentType: Person,
    name: 'uid',
    label: t.people.personFields.uid,
    operators: {...StringOperator.values},
    isCodeOnly: true,
    getValue: (obj) => obj is Person ? obj.uid : null,
  );

  FieldMetadata<String> get mainPhone => PhoneSearchFieldMetadata(
    parentType: Person,
    name: 'mainPhone',
    label: t.people.personFields.mainPhone,
  );
}
