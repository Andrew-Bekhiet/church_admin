import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/graphql/scalars/color.dart';
import 'package:church_admin/src/core/models/local_date_time_converter.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/color_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_range_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_time_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/spatial_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address.dart';
import 'package:church_admin/src/features/data_entry/domain/models/address_detail_fields.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/functions_object_image_info.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/object_image_info.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'store.freezed.dart';
part 'store.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'المتاجر', extensible: true)
class Store extends ViewableWithIDAndImage
    with _$Store
    implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;

  @override
  @JsonKey(defaultValue: '')
  @QueryableField(label: 'الاسم')
  final String name;

  @QueryableField(label: 'تفاصيل العنوان')
  final Address? address;

  @QueryableField(label: 'العائلة')
  final Family? family;

  @JsonKey(name: 'adminFamily')
  final String? familyId;

  @override
  @JsonKey(fromJson: colorFromInt, toJson: colorToInt)
  @QueryableField(label: 'اللون')
  final Color? color;

  @QueryableField(label: 'أخر تحديث البيانات')
  final LastRecordedByInfo? lastEdit;

  @LocalDateTimeConverter()
  @QueryableField(label: 'أخر تحديث للصورة')
  final DateTime? photoUpdatedAt;

  @override
  final String? blurhash;

  @JsonKey(includeToJson: false)
  final bool userCanEdit;

  @QueryableField(label: 'الموقع')
  Point? get geolocation => address?.geolocation;

  @override
  ObjectImageInfo get imageInfo =>
      FunctionsObjectImageInfo('stores', id, lastUpdatedTime: photoUpdatedAt);

  @override
  String get typeName => AdvancedQueriesMetadata().store.name;

  const Store({
    required this.id,
    required this.name,
    this.userCanEdit = false,
    this.address,
    this.family,
    this.familyId,
    this.color,
    this.lastEdit,
    this.photoUpdatedAt,
    this.blurhash,
  });

  factory Store.fromJson(Map<String, Object?> json) => _$StoreFromJson(json);

  @override
  Json toJson() => _$StoreToJson(this);

  Input_StoresInsertInput toInsertInput() => Input_StoresInsertInput(
    name: name,
    address: switch (address) {
      final address? => Input_AddressesObjRelInsertInput(
        data: address.toInsertInput(),
      ),
      null => null,
    },
    adminFamily: familyId?.toUuid(),
    color: colorToInt(color),
  );

  Input_StoresSetInput toUpdateInput(Store oldStore) => Input_StoresSetInput(
    name: name != oldStore.name ? name : null,
    adminFamily: familyId != oldStore.familyId ? familyId?.toUuid() : null,
    color: color != oldStore.color ? colorToInt(color) : null,
  );
}

class StoreFields extends _StoreFields with AddressDetailFields {
  @override
  FieldMetadata<Point> get geolocation =>
      address.redirectTo(AddressFields().geolocation, isExpandable: false);

  @override
  List<FieldMetadata<Object>> get allFields =>
      withAddressDetailFields(super.allFields);

  @override
  Map<String, FieldMetadata<Object>> get allFieldsByName =>
      withAddressDetailFieldsByName(super.allFieldsByName);

  StoreFields();
}
