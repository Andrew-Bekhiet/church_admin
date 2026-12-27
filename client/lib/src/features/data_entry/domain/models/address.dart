import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/spatial_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/district.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/store.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/to_json.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:uuid/uuid.dart';

part 'address.freezed.dart';
part 'address.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'العنوان')
class Address with _$Address implements ToJson {
  static const int houseCodeMaxLength = 5;

  static String? _streetNameWithoutPrefix(String? name) =>
      _withoutPrefix(name, RegExp('شارع|الشارع'));

  static String? _districtNameWithoutPrefix(String? name) =>
      _withoutPrefix(name, RegExp('حي|الحي|حى|الحى'));

  static String? _withoutPrefix(String? name, RegExp prefix) {
    if (name == null) return null;

    final strippedName = name.replaceAll(prefix, '').trim();

    return strippedName.isEmpty ? null : strippedName;
  }

  @QueryableField.self(codeOnly: true, orderable: false)
  final String? id;

  @QueryableField(label: 'المنطقة')
  final Area? area;

  final String countryIsoCode;

  @QueryableField(label: 'رقم العمارة')
  final String? houseCode;

  @QueryableField(label: 'الشارع')
  final Street? street;

  @QueryableField(label: 'الشارع الفرعي')
  final String? substreetName;

  @QueryableField(label: 'الحي')
  final District? district;

  @QueryableField(label: 'علامة مميزة')
  final String? specialLandmark;

  @QueryableField(label: 'رقم الدور')
  final int? storeyNumber;

  @QueryableField(label: 'رقم الشقة')
  final int? apartmentNumber;

  @QueryableField(label: 'العنوان الكامل')
  final String? fullAddressText;

  @JsonKey(fromJson: pointFromJson, toJson: pointToJson)
  @QueryableField(label: 'الموقع')
  final Point? geolocation;

  @QueryableField(label: 'العائلة')
  final Family? family;

  @QueryableField(label: 'المتجر')
  final Store? store;

  String get textComposedFromParts => [
    ?houseCode,
    if (_streetNameWithoutPrefix(street?.name) case final streetName?)
      'ش $streetName',
    if (_streetNameWithoutPrefix(substreetName) case final substreetName?)
      'متفرع من $substreetName',
    if (_districtNameWithoutPrefix(district?.name) case final districtName?)
      'حي $districtName',
    ?specialLandmark,
    if (storeyNumber == 0)
      'الدور الأرضي'
    else if (storeyNumber case final storeyNumber?)
      'الدور $storeyNumber',
    if (apartmentNumber case final apartmentNumber?) 'شقة $apartmentNumber',
  ].join(' ').trim();

  const Address({
    this.countryIsoCode = 'EG',
    this.id,
    this.area,
    this.houseCode,
    this.street,
    this.substreetName,
    this.district,
    this.specialLandmark,
    this.storeyNumber,
    this.apartmentNumber,
    this.fullAddressText,
    this.geolocation,
    this.family,
    this.store,
  });

  factory Address.fromJson(Map<String, Object?> json) =>
      _$AddressFromJson(json);

  factory Address.fromNominatimResponse(Map<String, Object?> data) {
    final addressData = switch (data['address']) {
      final Map<String, Object?> address => address,
      _ => const <String, Object?>{},
    };

    final String? houseCode = switch ((addressData['house_number'] as String?)
        ?.trim()) {
      final houseNumber?
          when houseNumber.isNotEmpty &&
              houseNumber.length <= houseCodeMaxLength =>
        houseNumber,
      _ => null,
    };
    final String? streetName = addressData['road'] as String?;
    final String? districtName =
        addressData['neighbourhood'] as String? ??
        addressData['allotments'] as String? ??
        addressData['quarter'] as String? ??
        addressData['suburb'] as String? ??
        addressData['district'] as String? ??
        addressData['city_district'] as String?;
    final String? countryCode = addressData['country_code']
        ?.toString()
        .toUpperCase();

    return Address(
      geolocation: Point.tryParse(data['lat'], data['lon']),
      houseCode: houseCode,
      street: streetName != null
          ? Street(id: Namespace.nil.value, name: streetName.trim())
          : null,
      district: districtName != null
          ? District(id: Namespace.nil.value, name: districtName.trim())
          : null,
      countryIsoCode: countryCode ?? 'EG',
    );
  }

  @override
  Json toJson() => _$AddressToJson(this);

  @override
  String toString() {
    if (fullAddressText case final fullAddressText?
        when fullAddressText.isNotEmpty) {
      return fullAddressText;
    }

    return textComposedFromParts;
  }

  Input_AddressesInsertInput toInsertInput() {
    return Input_AddressesInsertInput(
      countryIsoCode: countryIsoCode,
      districtId: district?.id.toUuid(),
      areaId: area?.id.toUuid(),
      streetId: street?.id.toUuid(),
      substreetName: substreetName,
      geolocation: geolocation?.toPostGISJson(),
      storeyNumber: storeyNumber,
      houseCode: houseCode,
      apartmentNumber: apartmentNumber,
      specialLandmark: specialLandmark,
      familyId: family?.id.toUuid(),
      storeId: store?.id.toUuid(),
    );
  }

  Input_AddressesSetInput toUpdateInput(Address old) {
    Input_AddressesSetInput result = Input_AddressesSetInput();

    if (old.countryIsoCode != countryIsoCode) {
      result = result.copyWith(countryIsoCode: countryIsoCode);
    }

    if (old.district?.id != district?.id) {
      result = result.copyWith(districtId: district?.id.toUuid());
    }

    if (old.area?.id != area?.id) {
      result = result.copyWith(areaId: area?.id.toUuid());
    }

    if (old.street?.id != street?.id) {
      result = result.copyWith(streetId: street?.id.toUuid());
    }

    if (old.substreetName != substreetName) {
      result = result.copyWith(substreetName: substreetName);
    }

    if (old.geolocation != geolocation) {
      result = result.copyWith(geolocation: geolocation?.toPostGISJson());
    }

    if (old.storeyNumber != storeyNumber) {
      result = result.copyWith(storeyNumber: storeyNumber);
    }

    if (old.houseCode != houseCode) {
      result = result.copyWith(houseCode: houseCode);
    }

    if (old.apartmentNumber != apartmentNumber) {
      result = result.copyWith(apartmentNumber: apartmentNumber);
    }

    if (old.specialLandmark != specialLandmark) {
      result = result.copyWith(specialLandmark: specialLandmark);
    }

    if (old.family?.id != family?.id) {
      result = result.copyWith(familyId: family?.id.toUuid());
    }

    if (old.store?.id != store?.id) {
      result = result.copyWith(storeId: store?.id.toUuid());
    }

    return result;
  }
}
