import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:church_admin_annotations/church_admin_annotations.dart';
import 'package:json_annotation/json_annotation.dart';

part 'areas_streets.g.dart';

/// Not intended to be used directly
///
/// Used only for statically typed queries
@Queryable()
@JsonSerializable()
class AreasStreets {
  @QueryableField()
  final Area area;
  @QueryableField()
  final Street street;
  @QueryableField(label: 'areaId')
  final String areaId;
  @QueryableField(label: 'streetId')
  final String streetId;

  const AreasStreets({
    required this.area,
    required this.street,
    required this.areaId,
    required this.streetId,
  });

  factory AreasStreets.fromJson(Map<String, dynamic> json) =>
      _$AreasStreetsFromJson(json);
}
