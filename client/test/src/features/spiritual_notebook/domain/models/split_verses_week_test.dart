import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

/// Weekdays: 2026-12-27 is a Sunday (0), 28 a Monday, 30 a Wednesday (3).
void main() {
  const sunday = DatedPassage(
    date: '2026-12-27',
    book: 'PSA',
    bookName: 'مزمور',
    chapter: 23,
    fromVerse: 1,
    toVerse: 3,
  );
  const nextSunday = DatedPassage(
    date: '2027-01-03',
    book: 'PSA',
    bookName: 'مزمور',
    chapter: 23,
    fromVerse: 4,
    toVerse: 6,
  );
  const wednesday = DatedPassage(
    date: '2026-12-30',
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 5,
    fromVerse: 3,
    toVerse: 3,
  );
  const monday = DatedPassage(
    date: '2026-12-28',
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 6,
    fromVerse: 1,
    toVerse: 2,
  );
  const split = SplitVerses(
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 5,
    perDay: 4,
    startDate: '2026-12-13',
    lastDay: '2027-01-06',
  );

  RuleItem verses(RuleVerses verses, {String? title = 'آيات'}) => RuleItem(
    key: 'v_0a0b0c0d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: title,
    verses: verses,
  );

  RuleWeekday on(int weekday, RuleVerses held) =>
      RuleWeekday(weekday: weekday, items: [verses(held)]);

  final byDay = RuleWeek.of([
    on(0, const DatedVerses(days: [sunday, nextSunday])),
    on(3, const DatedVerses(days: [wednesday])),
  ]);
  final splitWeek = RuleWeek.of([on(0, split), on(3, split)]);

  Map<int, List<String>> datesByDay(RuleWeek week) => {
    for (final day in week.weekdays)
      for (final item in day.items)
        if (item.verses case DatedVerses(:final days))
          day.weekday: [for (final passage in days) passage.date],
  };

  Map<int, RuleVerses?> versesByDay(RuleWeek week) => {
    for (final day in week.weekdays)
      for (final item in day.items) day.weekday: item.verses,
  };

  RuleItem shown(RuleWeek week) => week.entries.single.item;

  group('A split', () {
    test('gains a day with the same verses and title', () {
      final week = splitWeek.withEdit(
        SetRuleItem(
          verses(split.copyWith(perDay: 9), title: null),
          const {CoreWeekday.sunday, CoreWeekday.wednesday, CoreWeekday.friday},
        ),
      );

      expect(week.weekdays[5].items.single, verses(split));
      expect(versesByDay(week), {0: split, 3: split, 5: split});
    });

    test('edited is the same on every chosen day, and no longer named by the '
        'old title', () {
      final week = splitWeek.withEdit(
        SetRuleVerses(
          shown(splitWeek),
          split.copyWith(perDay: 2),
          days: const {CoreWeekday.wednesday, CoreWeekday.thursday},
        ),
      );

      expect(versesByDay(week), {
        3: split.copyWith(perDay: 2),
        4: split.copyWith(perDay: 2),
      });
      expect(
        [for (final day in week.weekdays) ...day.items.map((i) => i.title)],
        [null, null],
      );
    });

    test('edited without its first day keeps the one it had', () {
      final week = splitWeek.withEdit(
        SetRuleVerses(
          shown(splitWeek),
          const SplitVerses(book: 'MAT', chapter: 5, perDay: 2),
          days: const {CoreWeekday.sunday},
        ),
      );

      expect(
        (week.weekdays[0].items.single.verses! as SplitVerses).startDate,
        '2026-12-13',
      );
    });

    test('of another chapter starts anew', () {
      final week = splitWeek.withEdit(
        SetRuleVerses(
          shown(splitWeek),
          const SplitVerses(book: 'MAT', chapter: 6, perDay: 4),
          days: const {CoreWeekday.sunday},
        ),
      );

      expect(
        (week.weekdays[0].items.single.verses! as SplitVerses).startDate,
        isNull,
      );
    });

    test('edited in a week that lacks it keeps its first day', () {
      final week = RuleWeek.of(const []).withEdit(
        SetRuleVerses(
          verses(split),
          const SplitVerses(book: 'MAT', chapter: 5, perDay: 2),
          days: const {CoreWeekday.sunday},
        ),
      );

      expect(
        (week.weekdays[0].items.single.verses! as SplitVerses).startDate,
        '2026-12-13',
      );
    });

    test('of the same chapter number in another book starts anew', () {
      final week = splitWeek.withEdit(
        SetRuleVerses(
          shown(splitWeek),
          const SplitVerses(book: 'MRK', chapter: 5, perDay: 4),
          days: const {CoreWeekday.sunday},
        ),
      );

      expect(
        (week.weekdays[0].items.single.verses! as SplitVerses).startDate,
        isNull,
      );
    });

    test('starts where readings do when it has no first day, and a held one '
        'keeps its own', () {
      const anew = SplitVerses(book: 'MAT', chapter: 6, perDay: 4);
      final week = RuleWeek.of([
        on(0, split),
        RuleWeekday(
          weekday: 1,
          items: [verses(anew).copyWith(key: 'v_11111111')],
        ),
      ]).withSplitsStartingOn(const CairoDay(year: 2027, month: 1, day: 2));

      expect(
        [
          for (final day in week.weekdays)
            for (final item in day.items)
              (item.verses! as SplitVerses).startDate,
        ],
        ['2026-12-13', '2027-01-02'],
      );
    });

    test('never saved is not listed once taken out', () {
      final entries = RuleWeek.of(const []).entriesAsDraftOf(
        RuleWeek.of(const []),
        offered: [verses(split)],
      );

      expect(entries, isEmpty);
    });
  });
}
