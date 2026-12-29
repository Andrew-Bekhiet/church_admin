import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';

enum DateTimeOperator implements Operator<DateTime> {
  isOn('_eq', 'في نفس اليوم'),
  isAfter('_gt', 'بعد'),
  isOnOrAfter('_gte', 'في نفس اليوم أو بعد'),
  isBefore('_lt', 'قبل'),
  isOnOrBefore('_lte', 'في نفس اليوم أو قبل');

  final String _operatorValue;
  @override
  final String label;

  @override
  String get serializationId => 'DateOperator.$name';

  @override
  bool get acceptsValue => true;

  const DateTimeOperator(this._operatorValue, this.label);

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
