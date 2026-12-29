// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'store.dart';

// **************************************************************************
// QueryableFieldsGenerator
// **************************************************************************

class _StoreFields {
  _StoreFields();

  final FieldMetadata<Store> id = FieldMetadata<Store>(
    getValue: (obj) => obj is Store ? obj.id : null,
    parentType: Store,
    name: 'id',
    label: '=',
    isCodeOnly: false,
    operators: {...MultiSelectOperator.values},
  );

  final FieldMetadata<String> name = FieldMetadata<String>(
    getValue: (obj) => obj is Store ? obj.name : null,
    parentType: Store,
    name: 'name',
    label: t.places.storeFields.name,
    isCodeOnly: false,
    operators: {...StringOperator.values},
  );

  final FieldMetadata<Address> address = FieldMetadata<Address>(
    getValue: (obj) => obj is Store ? obj.address : null,
    parentType: Store,
    name: 'address',
    label: t.places.storeFields.address,
    isCodeOnly: false,
  );

  final FieldMetadata<Family> family = FieldMetadata<Family>(
    getValue: (obj) => obj is Store ? obj.family : null,
    parentType: Store,
    name: 'family',
    label: t.places.storeFields.family,
    isCodeOnly: false,
    operators: {
      ...MultiSelectOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<Color> color = FieldMetadata<Color>(
    getValue: (obj) => obj is Store ? obj.color : null,
    parentType: Store,
    name: 'color',
    label: t.places.storeFields.color,
    isCodeOnly: false,
    operators: {
      ...ColorOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<LastRecordedByInfo> lastEdit =
      FieldMetadata<LastRecordedByInfo>(
        getValue: (obj) => obj is Store ? obj.lastEdit : null,
        parentType: Store,
        name: 'lastEdit',
        label: t.places.storeFields.lastEdit,
        isCodeOnly: false,
        operators: {
          ...MultiSelectOperator.values,
          PrimitiveOperator.isNull,
          PrimitiveOperator.isNotNull,
        },
      );

  final FieldMetadata<DateTime> photoUpdatedAt = FieldMetadata<DateTime>(
    getValue: (obj) => obj is Store ? obj.photoUpdatedAt : null,
    parentType: Store,
    name: 'photoUpdatedAt',
    label: t.places.storeFields.photoUpdatedAt,
    isCodeOnly: false,
    operators: {
      ...DateTimeOperator.values,
      ...DateRangeOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<Point> geolocation = FieldMetadata<Point>(
    getValue: (obj) => obj is Store ? obj.geolocation : null,
    parentType: Store,
    name: 'geolocation',
    label: t.places.storeFields.geolocation,
    isCodeOnly: false,
    operators: {
      ...SpatialOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  late final List<FieldMetadata<Object>> allFields = [
    id,
    name,
    address,
    family,
    color,
    lastEdit,
    photoUpdatedAt,
    geolocation,
  ];

  late final Map<String, FieldMetadata<Object>> allFieldsByName = {
    'id': id,
    'name': name,
    'address': address,
    'family': family,
    'color': color,
    'lastEdit': lastEdit,
    'photoUpdatedAt': photoUpdatedAt,
    'geolocation': geolocation,
  };
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Store _$StoreFromJson(Map json) => Store(
  id: json['id'] as String? ?? '',
  name: json['name'] as String? ?? '',
  userCanEdit: json['userCanEdit'] as bool? ?? false,
  address: json['address'] == null
      ? null
      : Address.fromJson(Map<String, Object?>.from(json['address'] as Map)),
  family: json['family'] == null
      ? null
      : Family.fromJson(Map<String, Object?>.from(json['family'] as Map)),
  familyId: json['adminFamily'] as String?,
  color: colorFromInt((json['color'] as num?)?.toInt()),
  lastEdit: json['lastEdit'] == null
      ? null
      : LastRecordedByInfo.fromJson(
          Map<String, Object?>.from(json['lastEdit'] as Map),
        ),
  photoUpdatedAt: _$JsonConverterFromJson<String, DateTime>(
    json['photoUpdatedAt'],
    const LocalDateTimeConverter().fromJson,
  ),
  blurhash: json['blurhash'] as String?,
);

Map<String, dynamic> _$StoreToJson(Store instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'address': instance.address?.toJson(),
  'family': instance.family?.toJson(),
  'adminFamily': instance.familyId,
  'color': colorToInt(instance.color),
  'lastEdit': instance.lastEdit?.toJson(),
  'photoUpdatedAt': _$JsonConverterToJson<String, DateTime>(
    instance.photoUpdatedAt,
    const LocalDateTimeConverter().toJson,
  ),
  'blurhash': instance.blurhash,
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
