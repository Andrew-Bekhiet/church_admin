import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_edits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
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
  const bible = RuleItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 3,
    core: true,
  );
  final saved = RuleWeek.of(const [
    RuleWeekday(weekday: 0, items: [prime]),
  ]);

  group('RuleEdits', () {
    test('forgetting one that changes nothing keeps the others', () {
      final edits = const RuleEdits()
          .withEdit(
            const SetRuleItem(bible, {CoreWeekday.monday}),
            savedWeek: saved,
          )
          .withEdit(const RemoveRuleItem(prime), savedWeek: saved)
          .withEdit(
            const SetRuleItem(prime, {CoreWeekday.sunday}),
            savedWeek: saved,
          );

      expect(edits.items, [bible]);
    });

    test('an edit that changes nothing is not kept', () {
      expect(
        const RuleEdits().withEdit(
          const SetRuleItem(prime, {CoreWeekday.sunday}),
          savedWeek: saved,
        ),
        const RuleEdits(),
      );
    });

    test('a later edit adds the item as it was first edited', () {
      final draft = const RuleEdits()
          .withEdit(
            const SetRuleItem(bible, {CoreWeekday.monday}),
            savedWeek: saved,
          )
          .withEdit(
            SetRuleItem(bible.copyWith(target: 9), const {
              CoreWeekday.monday,
              CoreWeekday.tuesday,
            }),
            savedWeek: saved,
          )
          .applyTo(saved);

      expect(draft.itemWith(bible.key)?.onFirstDay, bible);
      expect(draft.itemWith(bible.key)?.commonTarget, 3);
    });

    test('later days replace earlier ones and keep the typed target', () {
      final draft = const RuleEdits()
          .withEdit(
            const SetRuleItem(bible, {
              CoreWeekday.sunday,
              CoreWeekday.monday,
            }, target: 7),
            savedWeek: saved,
          )
          .withEdit(
            const SetRuleItem(bible, {CoreWeekday.tuesday}),
            savedWeek: saved,
          )
          .applyTo(saved);

      expect(draft.itemWith(bible.key)?.days, {CoreWeekday.tuesday});
      expect(draft.itemWith(bible.key)?.commonTarget, 7);
    });
  });
}
