import 'package:church_admin/church_admin.dart';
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
          .withEdit(bible, const SetRuleItemDays({1}), saved: saved)
          .withEdit(prime, const RemoveRuleItem(), saved: saved)
          .withEdit(prime, const SetRuleItemDays({0}), saved: saved);

      expect(edits.items, [bible]);
    });

    test('an edit that changes nothing is not kept', () {
      expect(
        const RuleEdits().withEdit(
          prime,
          const SetRuleItemDays({0}),
          saved: saved,
        ),
        const RuleEdits(),
      );
    });

    test('a later edit adds the item as it was first edited', () {
      final draft = const RuleEdits()
          .withEdit(bible, const SetRuleItemDays({1}), saved: saved)
          .withEdit(
            bible.copyWith(target: 9),
            const SetRuleItemDays({1, 2}),
            saved: saved,
          )
          .applyTo(saved);

      expect(draft.itemWith(bible.key)?.first, bible);
      expect(draft.itemWith(bible.key)?.target, 3);
    });

    test('later days replace earlier ones and keep the typed target', () {
      final draft = const RuleEdits()
          .withEdit(
            bible,
            const SetRuleItemDays({0, 1}, target: 7),
            saved: saved,
          )
          .withEdit(bible, const SetRuleItemDays({2}), saved: saved)
          .applyTo(saved);

      expect(draft.itemWith(bible.key)?.days, {2});
      expect(draft.itemWith(bible.key)?.target, 7);
    });
  });
}
