import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';
import 'package:church_admin/src/features/maps/data/models/spatial.dart';

enum PointSpatialOperator implements Operator<Point> {
  intersects;

  @override
  String get label => t.advancedSearch.operator.intersects;

  @override
  String get serializationId => 'PointSpatialOperator.$name';

  @override
  bool get acceptsValue => true;

  const PointSpatialOperator();

  @override
  Json queryToJson(FieldMetadata field, Point filterValue) {
    return field.queryToJson({'_stIntersects': filterValue.toPostGISJson()});
  }

  @override
  Object serializeValue(Point value) {
    return value.toPostGISJson();
  }

  @override
  Point deserializeValue(Object? data) {
    if (data is Map<String, dynamic>) {
      return Point.fromJson(data);
    }
    throw ArgumentError('Cannot deserialize Point from $data');
  }
}
