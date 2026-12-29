import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_verses_in_words.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Weekdays: 2026-12-31 is a Thursday (4), 2027-01-03 a Sunday (0).
void main() {
  const split = SplitVerses(
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 5,
    perDay: 4,
    startDate: '2026-12-27',
    lastDay: '2027-01-12',
  );
  const thursday = DatedPassage(
    date: '2026-12-31',
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 5,
    fromVerse: 1,
    toVerse: 2,
  );
  const sunday = DatedPassage(
    date: '2027-01-03',
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 9,
    fromVerse: 1,
    toVerse: 2,
  );

  RuleItem item(RuleVerses verses) => RuleItem(
    key: 'v_0a0b0c0d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'آيات',
    verses: verses,
  );

  RuleWeek weekOf(Map<int, RuleVerses> verses) => RuleWeek.of([
    for (final MapEntry(key: day, value: held) in verses.entries)
      RuleWeekday(weekday: day, items: [item(held)]),
  ]);

  final saved = weekOf({0: split, 4: split});

  setUpAll(() => initializeDateFormatting('ar_EG'));

  String? detailIn(RuleWeek draft, {required RuleWeek asRead}) => draft
      .entriesAsDraftOf(asRead, savedWeek: saved, offered: const [])
      .single
      .item
      .verses
      ?.detailFrom(const CairoDay(year: 2026, month: 12, day: 27));

  RuleWeek onDays(Set<CoreWeekday> days) =>
      saved.withEdit(SetRuleItem(item(split), days));

  group('The last day of a split in a draft', () {
    test('is left out once its days change', () {
      expect(
        detailIn(onDays({CoreWeekday.sunday}), asRead: saved),
        '٤ آيات في اليوم',
      );
    });

    test('is left out when the draft was rebuilt on the new days', () {
      final draft = onDays({CoreWeekday.sunday});

      expect(detailIn(draft, asRead: draft), '٤ آيات في اليوم');
    });

    test('is shown again once the days are back', () {
      final back = onDays({CoreWeekday.sunday}).withEdit(
        SetRuleItem(item(split), const {
          CoreWeekday.sunday,
          CoreWeekday.thursday,
        }),
      );

      expect(
        detailIn(back, asRead: saved),
        '٤ آيات في اليوم، لحد ١٢ يناير ٢٠٢٧',
      );
    });

    test('stays in the draft, so days put back write what was read', () {
      final draft = onDays({CoreWeekday.sunday})
        ..entriesAsDraftOf(saved, offered: const []);

      expect(draft.itemWith('v_0a0b0c0d')?.onFirstDay.verses, split);
    });
  });

  test('verses left out of a save are named by their earliest date', () {
    final week = weekOf({
      0: const DatedVerses(days: [sunday]),
      4: const DatedVerses(days: [thursday]),
    });

    final leftOut = week.itemsLeftOutOf(RuleWeek.of(const []));

    expect(leftOut.single.nameInRuleIn(t), 'إنجيل متى ٥');
  });
}
