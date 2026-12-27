import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/point_spatial_operator.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';

class WithinDistanceOperator implements Operator<Point> {
  final double meters;

  @override
  String get label => t.advancedSearch.operator.withinDistance(meters: meters);

  @override
  String get serializationId => 'WithinDistanceOperator.$meters';

  @override
  bool get acceptsValue => true;

  @override
  int get hashCode => meters.hashCode;

  const WithinDistanceOperator(this.meters);

  @override
  Json queryToJson(FieldMetadata field, Point filterValue) {
    return field.queryToJson({
      '_stDWithin': {'distance': meters, 'from': filterValue.toPostGISJson()},
    });
  }

  @override
  Object serializeValue(Point value) =>
      PointSpatialOperator.intersects.serializeValue(value);

  @override
  Point deserializeValue(Object? data) =>
      PointSpatialOperator.intersects.deserializeValue(data);

  @override
  bool operator ==(Object other) =>
      other is WithinDistanceOperator && other.meters == meters;
}
