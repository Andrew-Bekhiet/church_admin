import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';

abstract interface class Operator<V> {
  /// A unique identifier for the operator type and its value.
  /// Used for serialization and deserialization.
  ///
  /// Example values: "LogicalOperator.and", "StringOperator.contains"
  String get serializationId;

  /// A human-readable label for the operator.
  String get label;

  bool get acceptsValue => true;

  /// Serializes the operator value.
  ///
  /// Example:
  /// - `StringOperator.contains().serializeValue('test')` -> {'_ilike': '%test%'}
  /// - `PrimitiveOperator.lt().serializeValue(5)` -> {'_lt': 5}
  /// - `LogicalOperator.and().serializeValue([filter1, filter2]) -> {'_and': [filter1.toSearchJson(), filter2.toSearchJson()]}`
  ///
  /// The returned Json should be compatible with the backend's expected format.
  Json queryToJson(FieldMetadata field, V filterValue);

  /// Serializes the filter value to a Json object.
  Object? serializeValue(V value);

  /// Deserializes a Json object to the operator's value type.
  V deserializeValue(Object? data);
}
