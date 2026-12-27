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
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/relationships/areas_streets.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/functions_object_image_info.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/object_image_info.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'street.freezed.dart';
part 'street.g.dart';

@freezed
@JsonSerializable()
@Queryable(label: 'الشوارع')
class Street extends ViewableWithIDAndImage
    with _$Street
    implements SerializableExtra {
  @override
  @JsonKey(defaultValue: '')
  @QueryableField.self()
  final String id;

  @override
  @JsonKey(defaultValue: '')
  @QueryableField(label: 'الاسم')
  final String name;

  @JsonKey(fromJson: lineFromJson, toJson: lineToJson)
  @QueryableField(label: 'الموقع')
  final Line? line;

  @override
  @JsonKey(fromJson: colorFromInt, toJson: colorToInt)
  @QueryableField(label: 'اللون')
  final Color? color;

  @LocalDateTimeConverter()
  @QueryableField(label: 'أخر تحديث للصورة')
  final DateTime? photoUpdatedAt;

  @override
  final String? blurhash;

  @JsonKey(fromJson: streetsAreasFromJson, toJson: streetsAreasToJson)
  @QueryableField.manyToMany(through: AreasStreets)
  final List<Area>? areas;

  @QueryableField(label: 'أخر افتقاد')
  final LastRecordedByInfo? lastVisit;

  @QueryableField(label: 'أخر تحديث البيانات')
  final LastRecordedByInfo? lastEdit;

  @JsonKey(includeToJson: false)
  final bool userCanEdit;

  @override
  ObjectImageInfo get imageInfo =>
      FunctionsObjectImageInfo('streets', id, lastUpdatedTime: photoUpdatedAt);

  @override
  String get typeName => AdvancedQueriesMetadata().street.name;

  const Street({
    required this.id,
    required this.name,
    this.userCanEdit = false,
    this.line,
    this.color,
    this.photoUpdatedAt,
    this.blurhash,
    this.areas,
    this.lastVisit,
    this.lastEdit,
  });

  factory Street.fromJson(Map<String, Object?> json) => _$StreetFromJson(json);

  @override
  Json toJson() => _$StreetToJson(this);

  Input_StreetsInsertInput toInsertInput() => Input_StreetsInsertInput(
    name: name,
    line: line?.asPostGISLineString(),
    color: colorToInt(color),
    areas: Input_AreasStreetsArrRelInsertInput(
      data:
          areas
              ?.map(
                (a) => Input_AreasStreetsInsertInput(areaId: a.id.toUuid()),
              )
              .toList() ??
          [],
      onConflict: Input_AreasStreetsOnConflict(
        constraint: Enum_AreasStreetsConstraint.areas_streets_pk,
      ),
    ),
  );

  Input_StreetsSetInput toUpdateInput({required Street oldStreet}) {
    Input_StreetsSetInput result = Input_StreetsSetInput();

    if (name != oldStreet.name) {
      result = result.copyWith(name: name);
    }

    if (line != oldStreet.line) {
      result = result.copyWith(line: line?.asPostGISLineString());
    }

    if (color != oldStreet.color) {
      result = result.copyWith(color: colorToInt(color));
    }

    return result;
  }
}

List<Area>? streetsAreasFromJson(List<dynamic>? data) => data
    ?.map((e) => Area.fromJson((e as Map)['area'] as Map<String, Object?>))
    .toList();
List<Json>? streetsAreasToJson(List<Area>? areas) =>
    areas?.map((e) => {'area': e.toJson()}).toList();
