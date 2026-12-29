import 'package:church_admin/src/core/graphql/scalars/color.dart';
import 'package:church_admin/src/core/models/local_date_time_converter.dart';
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
import 'package:church_admin/src/features/data_entry/domain/models/relationships/areas_streets.dart';
import 'package:church_admin/src/features/data_entry/domain/models/street.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/functions_object_image_info.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/object_image_info.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'area.freezed.dart';
part 'area.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'المناطق', extensible: true)
class Area extends ViewableWithIDAndImage
    with _$Area
    implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;

  @override
  @JsonKey(defaultValue: '')
  @QueryableField(label: 'الاسم')
  final String name;

  @JsonKey(fromJson: polygonFromJson, toJson: polygonToJson)
  @QueryableField(label: 'الموقع')
  final Polygon? bounds;

  @override
  @JsonKey(fromJson: colorFromInt, toJson: colorToInt)
  @QueryableField(label: 'اللون')
  final Color? color;

  @LocalDateTimeConverter()
  @QueryableField(label: 'أخر تحديث للصورة')
  final DateTime? photoUpdatedAt;

  @override
  final String? blurhash;

  @QueryableField(label: 'أخر افتقاد')
  final LastRecordedByInfo? lastVisit;

  @QueryableField(label: 'أخر تحديث البيانات')
  final LastRecordedByInfo? lastEdit;

  @JsonKey(fromJson: adminUsersFromJson, toJson: adminUsersToJson)
  @QueryableField.manyToMany(through: AdminOnData)
  final List<User>? adminUsers;

  @JsonKey(includeToJson: false)
  final bool userCanEdit;

  @override
  ObjectImageInfo get imageInfo =>
      FunctionsObjectImageInfo('areas', id, lastUpdatedTime: photoUpdatedAt);

  @override
  String get typeName => AdvancedQueriesMetadata().area.name;

  const Area({
    required this.id,
    required this.name,
    this.userCanEdit = false,
    this.bounds,
    this.color,
    this.photoUpdatedAt,
    this.blurhash,
    this.lastVisit,
    this.lastEdit,
    this.adminUsers,
  });

  factory Area.fromJson(Map<String, Object?> json) => _$AreaFromJson(json);

  @override
  Json toJson() => _$AreaToJson(this);
}

// Extends the generated private base, which only this library can see
// ignore: solid_lints/avoid_multiple_declarations_per_file
class AreaFields extends _AreaFields {
  static final AreaFields _instance = AreaFields._();

  FieldMetadata<AreasStreets> get streetsRel => FieldMetadata<AreasStreets>(
    parentType: Area,
    name: 'streets',
    label: 'الشوارع',
    isCodeOnly: true,
    isOrderable: false,
    getValue: (obj) => obj is Area ? [] : null,
  );

  FieldMetadata<Street> get streets => streetsRel.redirectTo(
    AreasStreetsFields().street,
    isExpandable: false,
    isOrderable: false,
  );

  @override
  List<FieldMetadata<Object>> get allFields => [...super.allFields, streets];

  @override
  Map<String, FieldMetadata<Object>> get allFieldsByName => {
    ...super.allFieldsByName,
    streets.name: streets,
  };

  factory AreaFields() => _instance;

  AreaFields._();
}

List<User>? adminUsersFromJson(List<dynamic>? data) => data
    ?.map((e) => User.fromJson((e as Map)['user'] as Map<String, Object?>))
    .toList();
List<Json>? adminUsersToJson(List<User>? users) =>
    users?.map((e) => {'user': e.toJson()}).toList();
