import 'package:church_admin/src/features/data_analysis/utils/date_time_range_single_day.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;

void main() {
  group('DateTimeRangeSingleDay', () {
    test('same-day range is a single day', () {
      final range = DateTimeRange(
        start: DateTime(2026, 7, 10),
        end: DateTime(2026, 7, 10),
      );

      expect(range.isSingleDay, isTrue);
    });

    test('two consecutive days are not a single day', () {
      final range = DateTimeRange(
        start: DateTime(2026, 7, 10),
        end: DateTime(2026, 7, 11),
      );

      expect(range.isSingleDay, isFalse);
    });
  });
}
