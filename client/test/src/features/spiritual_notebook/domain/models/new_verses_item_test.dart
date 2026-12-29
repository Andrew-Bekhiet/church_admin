import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const split = SplitVerses(book: 'MAT', chapter: 5, perDay: 4);

  test('new verses draw past a held key and are a check of one', () {
    final drawn = ['1111aaaa', '0a1b2c3d'];
    const held = RuleItem(
      key: 'v_1111aaaa',
      type: CoreItemType.check,
      target: 1,
      core: false,
    );

    final item =
        const NewVersesItem(
          split,
          chosenDays: {CoreWeekday.sunday, CoreWeekday.wednesday},
        ).toRuleItemAmong(
          const [held],
          newKeyHex: () => drawn.removeAt(0),
        );

    expect(
      item,
      const RuleItem(
        key: 'v_0a1b2c3d',
        type: CoreItemType.check,
        target: 1,
        core: false,
        verses: split,
      ),
    );
  });

  test('a new split is on the chosen days', () {
    expect(
      const NewVersesItem(
        split,
        chosenDays: {CoreWeekday.sunday, CoreWeekday.wednesday},
      ).days,
      {CoreWeekday.sunday, CoreWeekday.wednesday},
    );
  });

  test('new verses by day are on the weekdays of their dates', () {
    const byDay = DatedVerses(
      days: [
        DatedPassage(
          date: '2026-12-27',
          book: 'PSA',
          chapter: 1,
          fromVerse: 1,
          toVerse: 2,
        ),
        DatedPassage(
          date: '2026-12-30',
          book: 'PSA',
          chapter: 1,
          fromVerse: 3,
          toVerse: 4,
        ),
      ],
    );

    expect(const NewVersesItem(byDay).days, {
      CoreWeekday.sunday,
      CoreWeekday.wednesday,
    });
  });
}
