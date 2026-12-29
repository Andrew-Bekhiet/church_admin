import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/phone_search_field_metadata.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';

mixin PersonAccountAndPhoneFields {
  FieldMetadata<String> get uid => FieldMetadata<String>(
    parentType: Person,
    name: 'uid',
    label: 'معرف حساب المستخدم',
    operators: {...StringOperator.values},
    isCodeOnly: true,
    getValue: (obj) => obj is Person ? obj.uid : null,
  );

  FieldMetadata<String> get mainPhone => PhoneSearchFieldMetadata(
    parentType: Person,
    name: 'mainPhone',
    label: 'رقم الهاتف',
  );
}
