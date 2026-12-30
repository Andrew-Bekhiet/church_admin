import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/date_range_operator.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;

void main() {
  Matcher isStartOfLocalDay(DateTime day, {required String writtenAs}) =>
      isA<String>()
          .having(DateTime.parse, 'instant', day.toUtc())
          .having((bound) => bound, 'calendar day', startsWith(writtenAs));

  final filteredFields = <String, FieldMetadata>{
    'a day without a time': PersonFields().birthdate,
    'a moment of a day': PersonFields().photoUpdatedAt,
  };
  final days = [
    (
      'the last day of a month',
      DateTime(2026, 2, 28),
      '2026-02-28',
      DateTime(2026, 3),
      '2026-03-01',
    ),
    (
      'the day before summer time starts in Cairo',
      DateTime(2026, 4, 23),
      '2026-04-23',
      DateTime(2026, 4, 24),
      '2026-04-24',
    ),
  ];
  for (final MapEntry(key: fieldName, value: field) in filteredFields.entries) {
    for (final (dayName, day, dayText, nextDay, nextDayText) in days) {
      test('a range of $dayName matches the whole of that day on the phone '
          'for $fieldName', () {
        expect(
          Filter(
            field,
            DateRangeOperator.isBetween,
            DateTimeRange(start: day, end: day),
          ).queryToJson(),
          {
            '_and': [
              {
                field.name: {
                  '_gte': isStartOfLocalDay(day, writtenAs: dayText),
                },
              },
              {
                field.name: {
                  '_lt': isStartOfLocalDay(nextDay, writtenAs: nextDayText),
                },
              },
            ],
          },
        );
      });
    }
  }
}
