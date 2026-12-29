import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';
import 'package:intl/intl.dart';

enum BirthdayOperator implements Operator<String?> {
  equals;

  static final DateFormat valueFormat = DateFormat('MM-dd', 'en_US');

  @override
  final String label = '=';

  @override
  String get serializationId => 'BirthdayOperator.$name';

  @override
  bool get acceptsValue => true;

  const BirthdayOperator();

  @override
  Json queryToJson(FieldMetadata field, String? filterValue) {
    final value = filterValue ?? '';

    return field.queryToJson({'_ilike': value});
  }

  @override
  Object? serializeValue(String? value) => value;

  @override
  String? deserializeValue(Object? data) => data?.toString();
}
