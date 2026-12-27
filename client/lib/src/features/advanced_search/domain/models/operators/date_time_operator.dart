import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';

enum DateTimeOperator implements Operator<DateTime> {
  isOn('_eq'),
  isAfter('_gt'),
  isOnOrAfter('_gte'),
  isBefore('_lt'),
  isOnOrBefore('_lte');

  final String _operatorValue;

  @override
  String get serializationId => 'DateOperator.$name';

  @override
  bool get acceptsValue => true;

  const DateTimeOperator(this._operatorValue);

  @override
  Json queryToJson(FieldMetadata field, DateTime value) {
    return field.queryToJson({_operatorValue: value.toUtc().toIso8601String()});
  }

  @override
  Object serializeValue(DateTime value) => value.toUtc().toIso8601String();

  @override
  DateTime deserializeValue(Object? data) => data is String
      ? DateTime.parse(data).toLocal()
      : throw ArgumentError('Cannot deserialize DateTime from $data');
}
