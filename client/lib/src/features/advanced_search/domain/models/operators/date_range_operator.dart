import 'package:church_admin/src/core/graphql/scalars/date.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;

enum DateRangeOperator implements Operator<DateTimeRange> {
  isBetween;

  @override
  String get label => t.advancedSearch.operator.betweenDates;

  @override
  String get serializationId => 'DateRangeOperator.$name';

  @override
  bool get acceptsValue => true;

  @override
  Json queryToJson(FieldMetadata field, DateTimeRange filterValue) {
    return {
      '_and': [
        field.queryToJson({'_gte': dateToString(filterValue.start)}),
        field.queryToJson({'_lte': dateToString(filterValue.end)}),
      ],
    };
  }

  @override
  Object serializeValue(DateTimeRange value) {
    return {
      'start': dateToString(value.start),
      'end': dateToString(value.end),
    };
  }

  @override
  DateTimeRange deserializeValue(Object? data) {
    if (data case {'start': final String start, 'end': final String end}) {
      return DateTimeRange(
        start: dateFromString(start),
        end: dateFromString(end),
      );
    } else {
      throw ArgumentError('Cannot deserialize DateTimeRange from $data');
    }
  }
}
