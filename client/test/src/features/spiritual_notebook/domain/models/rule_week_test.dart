import 'package:church_admin/church_admin.dart';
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
  const visit = RuleItem(
    key: 'c_0a1b2c3d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'زيارة مريض',
  );
  const unknown = RuleItem(
    key: 'zz_new_kind',
    type: CoreItemType.count,
    target: 7,
    core: false,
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

  List<Json> written(List<RuleWeekday> weekdays) => [
    for (final day in weekdays) day.toWriteJson(),
  ];

  final mixed = weekOf(
    (day) => [
      if (day.isEven) prime,
      jesusPrayer.copyWith(target: day == 5 ? 100 : 50),
      if (day == 3) reading,
      if (day != 6) visit,
      if (day.isOdd) prime,
      unknown,
    ],
  );

  group('RuleWeek round trip', () {
    test('a week nobody edits is the week that was read', () {
      expect(RuleWeek.of(mixed).weekdays, mixed);
    });

    test('days sent out of order are put Sunday first', () {
      expect(RuleWeek.of(mixed.reversed.toList()).weekdays, mixed);
    });

    test('a day the Core left out is an empty day', () {
      final week = RuleWeek.of(const [
        RuleWeekday(weekday: 2, items: [prime]),
      ]);

      expect(week.weekdays, weekOf((day) => day == 2 ? [prime] : []));
    });

    test('grouping loses no item and no day', () {
      final regrouped = {
        for (final grouped in RuleWeek.of(mixed).items)
          for (final MapEntry(key: day, value: item)
              in grouped.itemByDay.entries)
            (day, item),
      };

      expect(regrouped, {
        for (final day in mixed)
          for (final item in day.items) (CoreWeekday.values[day.weekday], item),
      });
    });

    test('an item of a kind this version does not know is grouped too', () {
      expect(
        RuleWeek.of(mixed).itemWith(unknown.key)?.days,
        {
          CoreWeekday.sunday,
          CoreWeekday.monday,
          CoreWeekday.tuesday,
          CoreWeekday.wednesday,
          CoreWeekday.thursday,
          CoreWeekday.friday,
          CoreWeekday.saturday,
        },
      );
    });
  });

  group('RuleWeek edits', () {
    for (final (name, edit) in <(String, RuleItemEdit)>[
      (
        'new days',
        const SetRuleItem(jesusPrayer, {
          CoreWeekday.monday,
          CoreWeekday.tuesday,
        }),
      ),
      (
        'a new target',
        const SetRuleItem(jesusPrayer, {
          CoreWeekday.sunday,
          CoreWeekday.monday,
        }, target: 3),
      ),
      ('a removal', const RemoveRuleItem(jesusPrayer)),
    ]) {
      test('$name of one item leaves every other as it was, day by day', () {
        final week = RuleWeek.of([
          const RuleWeekday(weekday: 0, items: [prime, jesusPrayer, unknown]),
          RuleWeekday(
            weekday: 1,
            items: [visit, jesusPrayer, prime.copyWith(target: 2)],
          ),
          const RuleWeekday(weekday: 2, items: [reading]),
        ]);

        final edited = week.withEdit(edit);

        expect(
          [
            for (final day in edited.weekdays.take(3))
              day.items.where((item) => item.key != jesusPrayer.key),
          ],
          [
            [prime, unknown],
            [visit, prime.copyWith(target: 2)],
            [reading],
          ],
        );
      });
    }

    test('days an edit does not reach are written as they were read', () {
      final edited =
          RuleWeek.of(
            mixed,
          ).withEdit(
            const SetRuleItem(reading, {
              CoreWeekday.sunday,
              CoreWeekday.wednesday,
            }),
          );

      expect(
        written(edited.weekdays).sublist(1),
        written(mixed).sublist(1),
      );
    });

    test('choosing the days an item already has changes nothing', () {
      final edited = RuleWeek.of(
        mixed,
      ).withEdit(SetRuleItem(jesusPrayer, WeekdaySet.everyDay.days));

      expect(written(edited.weekdays), written(mixed));
    });

    test('new days with no new target keep each day at its own target', () {
      final edited =
          RuleWeek.of(
            mixed,
          ).withEdit(
            const SetRuleItem(jesusPrayer, {
              CoreWeekday.thursday,
              CoreWeekday.friday,
            }),
          );

      expect(
        edited
            .itemWith(jesusPrayer.key)
            ?.itemByDay
            .map(
              (day, item) => MapEntry(day, item.target),
            ),
        {CoreWeekday.thursday: 50, CoreWeekday.friday: 100},
      );
    });

    test('a new target is set on every chosen day', () {
      final edited =
          RuleWeek.of(
            mixed,
          ).withEdit(
            const SetRuleItem(jesusPrayer, {
              CoreWeekday.thursday,
              CoreWeekday.friday,
            }, target: 30),
          );

      expect(edited.itemWith(jesusPrayer.key)?.commonTarget, 30);
    });

    test('an item keeps its place in the days that have it', () {
      final edited = RuleWeek.of(mixed).withEdit(
        SetRuleItem(jesusPrayer, WeekdaySet.everyDay.days, target: 30),
      );

      expect(
        [
          for (final day in edited.weekdays)
            [for (final item in day.items) item.key],
        ],
        [
          for (final day in mixed) [for (final item in day.items) item.key],
        ],
      );
    });

    test('an item added to a day goes after what the day holds', () {
      final edited =
          RuleWeek.of(
            mixed,
          ).withEdit(
            const SetRuleItem(reading, {
              CoreWeekday.sunday,
              CoreWeekday.wednesday,
            }),
          );

      expect(edited.weekdays.first.items.last, reading);
    });

    test('a day that gains a raised item takes it at his own target', () {
      final edited =
          RuleWeek.of(const [
            RuleWeekday(weekday: 0, items: [jesusPrayer]),
          ]).withEdit(
            SetRuleItem(
              jesusPrayer.copyWith(
                target: 100,
                ownTarget: 50,
                raisedBy: classRule,
              ),
              const {CoreWeekday.sunday, CoreWeekday.monday},
            ),
          );

      expect(edited.weekdays[1].items, [jesusPrayer]);
    });

    test('a removed item is on no day', () {
      final edited = RuleWeek.of(mixed).withEdit(const RemoveRuleItem(visit));

      expect(edited.itemWith(visit.key), isNull);
    });

    test('a reading never asks for more than the Core takes', () {
      final edited =
          RuleWeek.of(
            mixed,
          ).withEdit(
            const SetRuleItem(reading, {
              CoreWeekday.sunday,
              CoreWeekday.wednesday,
            }, target: 99),
          );

      expect(
        edited.itemWith(reading.key)?.commonTarget,
        ReadingSpec.maxChaptersPerDay,
      );
    });

    test('a counted item never asks for more than the Core takes', () {
      final edited = RuleWeek.of(const []).withEdit(
        const SetRuleItem(jesusPrayer, {CoreWeekday.sunday}, target: 5000),
      );

      expect(edited.itemWith(jesusPrayer.key)?.commonTarget, 1000);
    });

    test('a target is never less than one', () {
      final edited =
          RuleWeek.of(
            mixed,
          ).withEdit(
            const SetRuleItem(jesusPrayer, {CoreWeekday.sunday}, target: 0),
          );

      expect(edited.itemWith(jesusPrayer.key)?.commonTarget, 1);
    });

    test('a reading already started keeps its first day; a new one starts '
        'with the rule', () {
      const newReading = RuleItem(
        key: 'r_0000ffff',
        type: CoreItemType.count,
        target: 1,
        core: false,
        reading: ReadingSpec(book: 'MRK', fromChapter: 1, toChapter: 16),
      );
      final sent =
          RuleWeek.of(const [
            RuleWeekday(weekday: 0, items: [reading, newReading]),
          ]).withNewReadingsStartingOn(
            const CairoDay(year: 2026, month: 12, day: 22),
          );

      expect(
        [for (final item in sent.weekdays.first.items) item.reading?.startDate],
        ['2026-12-01', '2026-12-22'],
      );
    });
  });

  group('RuleWeek of a day holding an item twice', () {
    final doubled = weekOf(
      (day) => [
        if (day == 1) ...[
          jesusPrayer.copyWith(target: 100),
          prime,
          jesusPrayer,
        ],
      ],
    );

    test('both are written back after another item is edited', () {
      final edited = RuleWeek.of(
        doubled,
      ).withEdit(const RemoveRuleItem(prime));

      expect(
        [for (final item in edited.weekdays[1].items) item.target],
        [100, 50],
      );
    });

    test('the item is shown once, as the day first holds it', () {
      final grouped = RuleWeek.of(doubled).itemWith(jesusPrayer.key);

      expect(
        (grouped?.days.single, grouped?.commonTarget),
        (
          CoreWeekday.monday,
          100,
        ),
      );
    });
  });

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
