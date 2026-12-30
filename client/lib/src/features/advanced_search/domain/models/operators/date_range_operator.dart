import 'package:church_admin/src/core/graphql/scalars/date.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange, DateUtils;

enum DateRangeOperator implements Operator<DateTimeRange> {
  isBetween;

  static const int _offsetPartDigits = 2;

  @override
  String get serializationId => 'DateRangeOperator.$name';

  @override
  bool get acceptsValue => true;

  /// Ends before the next day, so a field with a time includes the last day.
  @override
  Json queryToJson(FieldMetadata field, DateTimeRange filterValue) {
    return {
      '_and': [
        field.queryToJson({'_gte': _startOfDayWithOffset(filterValue.start)}),
        field.queryToJson({
          '_lt': _startOfDayWithOffset(
            DateUtils.addDaysToDate(filterValue.end, 1),
          ),
        }),
      ],
    };
  }

  // A `date` column reads the calendar day and drops the offset, where a UTC
  // instant would name the day before; a `timestamptz` column reads the
  // instant.
  String _startOfDayWithOffset(DateTime date) {
    final startOfDay = DateUtils.dateOnly(date);
    final offset = startOfDay.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final hours = offset.inHours.abs().toString().padLeft(
      _offsetPartDigits,
      '0',
    );
    final minutes = offset.inMinutes
        .abs()
        .remainder(Duration.minutesPerHour)
        .toString()
        .padLeft(_offsetPartDigits, '0');

    return '${startOfDay.toIso8601String()}$sign$hours:$minutes';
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
