import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/known_field_name.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_by.freezed.dart';
part 'order_by.g.dart';

@freezed
@JsonSerializable()
class OrderBy with _$OrderBy {
  @JsonKey(
    fromJson: fieldMetadataFromJson,
    toJson: fieldMetadataToJson,
  )
  final FieldMetadata field;

  /// [value] is either OrderBy or Enum_OrderBy
  @JsonKey(
    fromJson: orderByValueFromJson,
    toJson: orderByValueToJson,
  )
  final OrderByValue value;

  OrderBy({
    required this.field,
    this.value = OrderByValue.asc,
  }) : assert(field.isOrderable, 'Field ${field.name} is not orderable.');

  factory OrderBy.fromJson(Map<String, Object?> json) =>
      _$OrderByFromJson(json);

  Map<String, dynamic> toJson() => _$OrderByToJson(this);

  Json toSearchJson() {
    return field.serializeOrderBy(value.serializedName);
  }

  FieldMetadata getSecondLineField() {
    final subFields = AdvancedQueriesMetadata()
        .allQueryablesByType[field.type]
        ?.fieldsMetadataByName;

    final nameSubField = KnownFieldName.id.isNameOf(field)
        ? null
        : subFields?['name'];

    return nameSubField != null ? field.redirectTo(nameSubField) : field;
  }
}

OrderByValue orderByValueFromJson(Object? data) => data is String
    ? OrderByValue.values.firstWhere(
        (e) => e.name == data,
        orElse: () => OrderByValue.asc,
      )
    : OrderByValue.asc;

Object orderByValueToJson(OrderByValue value) => value.name;

FieldMetadata fieldMetadataFromJson(Object? data) => switch (data) {
  final Map<Object?, Object?> map => FieldMetadata.fromJson(Json.from(map)),
  _ => throw StateError('A stored order-by field is a JSON object: $data'),
};

Json fieldMetadataToJson(FieldMetadata field) => field.toJson();

enum OrderByValue {
  asc,
  desc;

  String get serializedName => switch (this) {
    OrderByValue.asc => 'ASC_NULLS_LAST',
    OrderByValue.desc => 'DESC_NULLS_LAST',
  };
}
