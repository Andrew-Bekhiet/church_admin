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

  group('Verses by day', () {
    test('are one item over its weekdays, with all its dates in order', () {
      expect(byDay.items.single.days, {
        CoreWeekday.sunday,
        CoreWeekday.wednesday,
      });
      expect(
        shown(byDay).verses,
        const DatedVerses(days: [sunday, wednesday, nextSunday]),
      );
    });

    test('added anew put each date on its own weekday', () {
      final week = RuleWeek.of(const []).withEdit(
        SetRuleItem(
          verses(const DatedVerses(days: [sunday, wednesday, nextSunday])),
          const {
            CoreWeekday.sunday,
            CoreWeekday.monday,
            CoreWeekday.tuesday,
            CoreWeekday.wednesday,
            CoreWeekday.thursday,
            CoreWeekday.friday,
            CoreWeekday.saturday,
          },
        ),
      );

      expect(datesByDay(week), {
        0: ['2026-12-27', '2027-01-03'],
        3: ['2026-12-30'],
      });
    });

    test('edited leave the item on exactly the weekdays of their dates', () {
      final week = byDay.withEdit(
        SetRuleVerses(
          shown(byDay),
          const DatedVerses(days: [sunday, monday]),
          days: const {},
        ),
      );

      expect(datesByDay(week), {
        0: ['2026-12-27'],
        1: ['2026-12-28'],
      });
    });

    test('saved again as they were held keep what was read', () {
      final week = byDay.withEdit(
        SetRuleVerses(
          shown(byDay),
          const DatedVerses(days: [nextSunday, wednesday, sunday]),
          days: const {},
        ),
      );

      expect(week, byDay);
    });

    test('keep every date on its weekday when other days are chosen for the '
        'item', () {
      final week = byDay.withEdit(
        SetRuleItem(shown(byDay), const {
          CoreWeekday.monday,
          CoreWeekday.tuesday,
        }),
      );

      expect(week, byDay);
    });

    test('keep every date when one day of the week is edited', () {
      final sundayEntry = byDay.entriesOn(CoreWeekday.sunday).single.item;

      final week = byDay.withEdit(
        SetRuleItem(sundayEntry, const {
          CoreWeekday.sunday,
          CoreWeekday.friday,
        }),
      );

      expect(week, byDay);
    });

    test('put back after their removal have every date again, in a week that '
        'no longer lists them', () {
      final empty = RuleWeek.of(const []);
      final gone = empty
          .entriesAsDraftOf(
            empty,
            offered: [byDay.entriesOn(CoreWeekday.sunday).single.item],
            savedWeek: byDay,
          )
          .single;

      final week = empty.withEdit(
        SetRuleItem(gone.item, const {CoreWeekday.sunday}),
      );

      expect(datesByDay(week), {
        0: ['2026-12-27', '2027-01-03'],
        3: ['2026-12-30'],
      });
    });

    test('listed as a week was read carry every date', () {
      final listed = byDay.items.single.whole;

      expect(
        listed.verses,
        const DatedVerses(days: [sunday, wednesday, nextSunday]),
      );
    });
  });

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

  test('verses by day lose every message without one', () {
    const written = DatedVerses(
      days: [
        DatedPassage(
          date: '2026-12-27',
          book: 'PSA',
          chapter: 23,
          fromVerse: 1,
          toVerse: 3,
          message: 'احفظهم',
        ),
      ],
      remindAt: '07:00',
    );

    expect(written.withoutMessage().toWriteJson(), {
      'mode': 'by_day',
      'remind_at': '07:00',
      'days': [
        {
          'date': '2026-12-27',
          'book': 'PSA',
          'chapter': 23,
          'from_verse': 1,
          'to_verse': 3,
        },
      ],
    });
  });

  test('a mode this version does not know stays on its days', () {
    const unknown = UnknownVerses({'mode': 'by_week'});
    final week = RuleWeek.of([on(2, unknown)]);

    final edited = week.withEdit(
      SetRuleItem(shown(week), const {
        CoreWeekday.thursday,
        CoreWeekday.friday,
      }),
    );

    expect(edited, week);
  });

  group('Changes to a saved rule', () {
    const edits = RuleEdits();

    test('days chosen after the verses were edited keep that edit', () {
      final changed = edits
          .withEdit(
            SetRuleVerses(
              shown(splitWeek),
              split.copyWith(perDay: 2),
              days: const {CoreWeekday.sunday, CoreWeekday.wednesday},
            ),
            savedWeek: splitWeek,
          )
          .withEdit(
            SetRuleItem(shown(splitWeek), const {CoreWeekday.saturday}),
            savedWeek: splitWeek,
          );

      expect(versesByDay(changed.applyTo(splitWeek)), {
        6: split.copyWith(perDay: 2),
      });
    });

    test('no days chosen after the dates were edited remove the item', () {
      final changed = edits
          .withEdit(
            SetRuleVerses(
              shown(byDay),
              const DatedVerses(days: [monday]),
              days: const {},
            ),
            savedWeek: byDay,
          )
          .withEdit(
            SetRuleItem(shown(byDay), const {}),
            savedWeek: byDay,
          );

      expect(changed.applyTo(byDay).items, isEmpty);
    });

    test('dates put back as they were are forgotten', () {
      final changed = edits
          .withEdit(
            SetRuleVerses(
              shown(byDay),
              const DatedVerses(days: [monday]),
              days: const {},
            ),
            savedWeek: byDay,
          )
          .withEdit(
            SetRuleVerses(
              shown(byDay),
              const DatedVerses(days: [sunday, wednesday, nextSunday]),
              days: const {},
            ),
            savedWeek: byDay,
          );

      expect(changed, const RuleEdits());
    });
  });
}
