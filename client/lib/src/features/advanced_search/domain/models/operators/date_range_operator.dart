import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;

enum DateRangeOperator implements Operator<DateTimeRange> {
  isBetween;

  @override
  String get label => 'بين تاريخين';

  @override
  String get serializationId => 'DateRangeOperator.$name';

  @override
  bool get acceptsValue => true;

  /// Ends before the next day, so a field with a time includes the last day.
  @override
  Json queryToJson(FieldMetadata field, DateTimeRange filterValue) {
    return {
      '_and': [
        field.queryToJson({'_gte': dateToString(filterValue.start)}),
        field.queryToJson({
          '_lt': dateToString(DateUtils.addDaysToDate(filterValue.end, 1)),
        }),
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
