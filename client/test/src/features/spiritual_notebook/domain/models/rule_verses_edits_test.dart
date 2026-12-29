import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_edits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const split = SplitVerses(
    book: 'MAT',
    chapter: 5,
    perDay: 4,
    startDate: '2026-12-13',
  );
  const item = RuleItem(
    key: 'v_0a0b0c0d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'آيات',
    verses: split,
  );
  final saved = RuleWeek.of(const [
    RuleWeekday(weekday: 0, items: [item]),
    RuleWeekday(weekday: 3, items: [item]),
  ]);
  const faster = SplitVerses(book: 'MAT', chapter: 5, perDay: 9);

  test('a verses edit, its days, its removal and its return leave one edit, '
      'and putting it all back leaves none', () {
    const edits = RuleEdits();

    final edited = edits.withEdit(
      const SetRuleVerses(
        item,
        faster,
        days: {CoreWeekday.sunday, CoreWeekday.wednesday},
      ),
      savedWeek: saved,
    );
    final onMonday = edited.withEdit(
      const SetRuleItem(item, {CoreWeekday.monday}),
      savedWeek: saved,
    );
    final week = onMonday.applyTo(saved);

    expect(week.itemWith('v_0a0b0c0d')?.days, {CoreWeekday.monday});
    expect(
      week.itemWith('v_0a0b0c0d')?.onFirstDay.verses,
      faster.copyWith(startDate: '2026-12-13'),
    );

    final removed = onMonday.withEdit(
      const RemoveRuleItem(item),
      savedWeek: saved,
    );

    expect(removed.applyTo(saved).items, isEmpty);

    final back = removed.withEdit(
      const SetRuleVerses(
        item,
        split,
        days: {CoreWeekday.sunday, CoreWeekday.wednesday},
      ),
      savedWeek: saved,
    );

    expect(back, const RuleEdits());
  });
}
