import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_edits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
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
