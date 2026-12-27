import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';

enum SpatialOperator implements Operator<Polygon> {
  intersects;

  @override
  String get label => t.advancedSearch.operator.intersects;

  @override
  String get serializationId => 'SpatialOperator.$name';

  @override
  bool get acceptsValue => true;

  const SpatialOperator();

  @override
  Json queryToJson(FieldMetadata field, Polygon filterValue) {
    return field.queryToJson({'_stIntersects': filterValue.asPostGISPolygon()});
  }

  @override
  Object serializeValue(Polygon value) {
    return value.asPostGISPolygon() ??
        (throw StateError('A spatial filter has a non-empty polygon'));
  }

  @override
  Polygon deserializeValue(Object? data) {
    if (data is Map<String, dynamic>) {
      return Polygon.fromJson(data);
    }
    throw ArgumentError('Cannot deserialize Spatial from $data');
  }
}
