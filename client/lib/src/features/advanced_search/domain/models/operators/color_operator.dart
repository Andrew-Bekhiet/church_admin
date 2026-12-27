import 'package:church_admin/src/core/graphql/scalars/color.dart';
import 'package:church_admin/src/core/utils/color_argb_value.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';
import 'package:flutter/widgets.dart';

enum ColorOperator implements Operator<Color?> {
  eq('_eq', 'يساوي'),
  neq('_neq', 'لا يساوي');

  @override
  final String label;
  final String _value;

  @override
  String get serializationId => 'ColorOperator.$name';

  @override
  bool get acceptsValue => true;

  const ColorOperator(this._value, this.label);

  @override
  Json queryToJson(FieldMetadata field, Color? filterValue) {
    if (filterValue == null) {
      return field.queryToJson({'_isNull': this == ColorOperator.eq});
    }

    return field.queryToJson({_value: filterValue.toARGB32()});
  }

  @override
  Object? serializeValue(Color? value) {
    return colorToInt(value);
  }

  @override
  Color? deserializeValue(Object? data) {
    return colorFromInt(data as int?);
  }
}
