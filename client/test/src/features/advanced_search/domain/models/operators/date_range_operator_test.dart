import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final lastDayOfMonth = DateTime(2026, 2, 28);

  final filteredFields = <String, FieldMetadata>{
    'a day without a time': PersonFields().birthdate,
    'a moment of a day': PersonFields().photoUpdatedAt,
  };
  for (final MapEntry(key: name, value: field) in filteredFields.entries) {
    test('a range of one day matches the whole of that day for $name', () {
      expect(
        Filter(
          field,
          DateRangeOperator.isBetween,
          DateTimeRange(start: lastDayOfMonth, end: lastDayOfMonth),
        ).queryToJson(),
        {
          '_and': [
            {
              field.name: {'_gte': '2026-02-28'},
            },
            {
              field.name: {'_lt': '2026-03-01'},
            },
          ],
        },
      );
    });
  }
}
