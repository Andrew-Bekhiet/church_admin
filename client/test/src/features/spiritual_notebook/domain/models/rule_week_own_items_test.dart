import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  RuleItem item(String key, [RuleSource? source]) => RuleItem(
    key: key,
    type: CoreItemType.check,
    target: 1,
    core: false,
    source: source == null ? null : ItemSource(kind: source),
  );

  group("A servant's own week", () {
    test('is shown apart without the items he added himself', () {
      final week = RuleWeek.of([
        RuleWeekday(
          weekday: 0,
          items: [
            item('fasting', RuleSource.program),
            item('c_11111111', RuleSource.own),
          ],
        ),
      ]);

      final left = week.withoutOwnItems();

      expect(
        [for (final held in left.weekdays.first.items) held.key],
        [
          'fasting',
        ],
      );
    });

    test('drops what his rule holds, on the days it holds it', () {
      final own = RuleWeek.of([
        RuleWeekday(weekday: 0, items: [item('fasting'), item('c_11111111')]),
        RuleWeekday(weekday: 1, items: [item('fasting')]),
      ]);

      final left = own.withoutItemsHeldBy([
        RuleWeekday(
          weekday: 0,
          items: [
            item('fasting', RuleSource.cohort),
            item('c_11111111', RuleSource.own),
          ],
        ),
      ]);

      expect(
        {
          for (final day in left.weekdays.take(2))
            day.weekday: [for (final held in day.items) held.key],
        },
        {
          0: ['c_11111111'],
          1: ['fasting'],
        },
      );
    });
  });
}
