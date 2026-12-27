import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/district.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';

mixin AddressDetailFields {
  FieldMetadata<Address> get address;

  FieldMetadata<Area> get area =>
      address.redirectTo(AddressFields().area, isExpandable: false);

  FieldMetadata<Street> get street =>
      address.redirectTo(AddressFields().street, isExpandable: false);

  FieldMetadata<District> get district =>
      address.redirectTo(AddressFields().district, isExpandable: false);

  FieldMetadata<String> get fullAddressText =>
      address.redirectTo(AddressFields().fullAddressText, isExpandable: false);

  List<FieldMetadata<Object>> withAddressDetailFields(
    List<FieldMetadata<Object>> fields,
  ) => [...fields, fullAddressText, area, street, district];

  Map<String, FieldMetadata<Object>> withAddressDetailFieldsByName(
    Map<String, FieldMetadata<Object>> fieldsByName,
  ) => {
    ...fieldsByName,
    fullAddressText.name: fullAddressText,
    area.name: area,
    street.name: street,
    district.name: district,
  };
}
