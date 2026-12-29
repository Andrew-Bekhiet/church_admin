import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  const jesusPrayer = RuleItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 50,
    core: false,
  );
  const reading = RuleItem(
    key: 'r_0000abcd',
    type: CoreItemType.count,
    target: 2,
    core: false,
    reading: ReadingSpec(
      book: 'ACT',
      bookName: 'أعمال الرسل',
      fromChapter: 1,
      toChapter: 28,
      startDate: '2026-12-01',
    ),
  );
  const classRule = ItemSource(
    kind: RuleSource.cohort,
    cohortId: 'cohort-1',
    cohortName: 'رابعة',
    ruleId: 'rule-1',
  );

  List<RuleWeekday> weekOf(List<RuleItem> Function(int day) itemsOn) => [
    for (int day = 0; day < DateTime.daysPerWeek; day++)
      RuleWeekday(weekday: day, items: itemsOn(day)),
  ];

  group('RuleWeek of a rule a class raises', () {
    final rule = RuleView(
      source: RuleSource.personal,
      setByKind: 'account',
      fullRuleSource: const ItemSource(kind: RuleSource.personal),
      offeredItems: const [prime, jesusPrayer],
      weekdays: weekOf(
        (day) => [
          prime,
          if (day == 0)
            jesusPrayer.copyWith(
              target: 100,
              ownTarget: 50,
              raisedBy: classRule,
            )
          else
            jesusPrayer,
          reading.copyWith(source: classRule),
        ],
      ),
    );

    test('shown, the raised day keeps its raise', () {
      final shown = RuleWeek.of(rule.weekdays).itemWith(jesusPrayer.key);

      expect(
        (
          shown?.commonTarget,
          shown?.itemByDay[CoreWeekday.sunday]?.raisedBy,
          shown?.itemByDay[CoreWeekday.monday],
        ),
        (null, classRule, jesusPrayer),
      );
    });

    test('edited, the raise and the class items never enter his own rule', () {
      final edited =
          RuleWeek.of(
            rule.ownPart.weekdays,
          ).withEdit(
            const SetRuleItem(prime, {CoreWeekday.sunday, CoreWeekday.monday}),
          );

      expect(
        edited.weekdays,
        weekOf((day) => [if (day < 2) prime, jesusPrayer]),
      );
    });
  });
}
