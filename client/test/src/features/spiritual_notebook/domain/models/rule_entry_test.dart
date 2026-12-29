import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/item_source_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_entry_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_entry_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const servantsCohort = CoreCohort(
    id: 'cohort-4',
    ref: 'srv:service-1',
    name: 'الخدام',
    kind: CoreCohortKind.servants,
    deleted: false,
  );
  const serviceCohort = CoreCohort(
    id: 'cohort-2',
    ref: 'svc:service-1',
    name: 'ثانوي',
    kind: CoreCohortKind.service,
    deleted: false,
  );

  group('ItemSource.tagInWords', () {
    for (final (name, source, tag) in const [
      (
        "the program's",
        ItemSource(kind: RuleSource.program),
        'قانون المرحلة',
      ),
      (
        'his own, set by another',
        ItemSource(kind: RuleSource.personal, setByName: 'أبونا أنطونيوس'),
        'من أبونا أنطونيوس',
      ),
      (
        'his own, set by nobody named',
        ItemSource(kind: RuleSource.personal, setByName: ''),
        null,
      ),
      (
        "a class's",
        ItemSource(
          kind: RuleSource.cohort,
          cohortId: 'cohort-1',
          cohortName: 'رابعة',
        ),
        'من قانون الفصل',
      ),
      (
        "a service's",
        ItemSource(
          kind: RuleSource.cohort,
          cohortId: 'cohort-2',
          cohortName: 'ثانوي',
        ),
        'من قانون الخدمة',
      ),
      (
        "the servants'",
        ItemSource(
          kind: RuleSource.cohort,
          cohortId: 'cohort-4',
          cohortName: 'الخدام',
        ),
        'من قانون الخدام',
      ),
      (
        "an unknown cohort's",
        ItemSource(
          kind: RuleSource.cohort,
          cohortId: 'cohort-9',
          cohortName: 'إعدادي',
        ),
        'من قانون إعدادي',
      ),
    ]) {
      test('an item that is $name is tagged by where it came from', () {
        expect(
          source.tagIn(
            t,
            known: const [classCohort, serviceCohort, servantsCohort],
          ),
          tag,
        );
      });
    }
  });

  group('RuleEntry sources over the week', () {
    const own = RuleItem(
      key: 'prayer_prime',
      type: CoreItemType.check,
      target: 1,
      core: true,
      source: ItemSource(kind: RuleSource.personal),
    );
    RuleItem ofRuleIn(CoreCohort cohort) => own.copyWith(
      source: ItemSource(
        kind: RuleSource.cohort,
        cohortId: cohort.id,
        cohortName: cohort.name,
        ruleId: 'rule of ${cohort.id}',
      ),
    );
    const otherClass = CoreCohort(
      id: 'cohort-3',
      ref: 'cls:class-3',
      name: 'خامسة',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );
    final ofClass = ofRuleIn(classCohort);
    final ofService = ofRuleIn(serviceCohort);

    for (final (name, itemByDay, sources) in [
      (
        'a class that adds it on a later day is named with that day',
        {0: own, 1: own, 2: own, 3: own, 4: own, 5: ofClass},
        [const RuleEntrySource('من قانون الفصل', daysInWords: 'جمعة')],
      ),
      (
        'a class that adds it on the first day is named with that day only',
        {0: ofClass, 1: own, 2: own},
        [const RuleEntrySource('من قانون الفصل', daysInWords: 'أحد')],
      ),
      (
        'a class and a service are each named with their days',
        {0: own, 1: ofClass, 3: ofClass, 5: ofService},
        [
          const RuleEntrySource('من قانون الفصل', daysInWords: 'اتنين، أربع'),
          const RuleEntrySource('من قانون الخدمة', daysInWords: 'جمعة'),
        ],
      ),
      (
        'two classes are two sources, though their tags read the same',
        {0: ofClass, 5: ofRuleIn(otherClass)},
        [
          const RuleEntrySource('من قانون الفصل', daysInWords: 'أحد'),
          const RuleEntrySource('من قانون الفصل', daysInWords: 'جمعة'),
        ],
      ),
      (
        'one source on every day of the item is named with no days',
        {0: ofClass, 5: ofClass},
        [const RuleEntrySource('من قانون الفصل')],
      ),
    ]) {
      test(name, () {
        final week = RuleWeek.of([
          for (final MapEntry(key: day, value: item) in itemByDay.entries)
            RuleWeekday(weekday: day, items: [item]),
        ]);

        expect(
          week.entries.single.sourcesIn(
            t,
            known: const [classCohort, serviceCohort, otherClass],
          ),
          sources,
        );
      });
    }
  });

  group('RuleEntry', () {
    const metanoia = RuleItem(
      key: 'metanoia',
      type: CoreItemType.count,
      target: 12,
      core: false,
    );
    final week = RuleWeek.of([
      const RuleWeekday(weekday: 0, items: [metanoia]),
      RuleWeekday(weekday: 2, items: [metanoia.copyWith(target: 40)]),
    ]);

    test('over the week it says the least and the most of its target', () {
      expect(week.entries.single.numberIn(t), '١٢ لـ ٤٠');
    });

    test('a day has its own items, each at the target of that day', () {
      expect(
        [
          for (final day in [
            CoreWeekday.sunday,
            CoreWeekday.monday,
            CoreWeekday.tuesday,
          ])
            [for (final entry in week.entriesOn(day)) entry.numberIn(t)],
        ],
        [
          ['١٢'],
          <String?>[],
          ['٤٠'],
        ],
      );
    });

    test('the week says the days of an item, and a picked day does not', () {
      expect(
        [
          week.entriesOn(null).single.daysIn(t),
          week.entriesOn(CoreWeekday.tuesday).single.daysIn(t),
        ],
        ['أحد، تلات', null],
      );
    });

    test('a unit that differs by day is said of the most', () {
      const chapters = RuleItem(
        key: 'bible',
        type: CoreItemType.count,
        target: 1,
        core: false,
      );
      final week = RuleWeek.of([
        const RuleWeekday(weekday: 0, items: [chapters]),
        RuleWeekday(weekday: 2, items: [chapters.copyWith(target: 3)]),
      ]);

      expect(week.entries.single.tileCaptionIn(t), 'إصحاحات');
    });

    test('under a number it says what the number counts', () {
      const chapters = RuleItem(
        key: 'bible',
        type: CoreItemType.count,
        target: 3,
        core: false,
      );

      expect(
        [
          HeldRuleEntry.onDay(CoreWeekday.sunday, chapters).tileCaptionIn(t),
          const OfferedRuleEntry(chapters).tileCaptionIn(t),
        ],
        ['إصحاحات', 'الكتاب'],
      );
    });

    test('a day is tagged with where the item of that day came from', () {
      final week = RuleWeek.of([
        RuleWeekday(
          weekday: 0,
          items: [
            metanoia.copyWith(
              source: const ItemSource(
                kind: RuleSource.cohort,
                cohortId: 'cohort-1',
              ),
            ),
          ],
        ),
        RuleWeekday(
          weekday: 1,
          items: [
            metanoia.copyWith(
              source: const ItemSource(kind: RuleSource.program),
            ),
          ],
        ),
      ]);

      expect(week.entriesOn(CoreWeekday.monday).single.sourcesIn(t), const [
        RuleEntrySource('قانون المرحلة'),
      ]);
    });

    group('raised', () {
      const classRule = ItemSource(
        kind: RuleSource.cohort,
        cohortId: 'cohort-1',
        cohortName: 'رابعة',
        ruleId: 'rule-1',
      );
      final raised = metanoia.copyWith(
        target: 100,
        ownTarget: 12,
        raisedBy: classRule,
      );

      for (final (name, saturday, raises) in [
        (
          'on some of its days says which',
          metanoia,
          ['زوّده قانون فصل رابعة لـ ١٠٠: جمعة'],
        ),
        (
          'on all its days names none',
          raised,
          ['زوّده قانون فصل رابعة لـ ١٠٠'],
        ),
        (
          'to two numbers says both',
          raised.copyWith(target: 150),
          [
            'زوّده قانون فصل رابعة لـ ١٠٠: جمعة',
            'زوّده قانون فصل رابعة لـ ١٥٠: سبت',
          ],
        ),
      ]) {
        test('an item $name', () {
          final week = RuleWeek.of([
            RuleWeekday(weekday: 5, items: [raised]),
            RuleWeekday(weekday: 6, items: [saturday]),
          ]);

          expect(
            week.entries.single.raisesIn(t, known: const [classCohort]),
            raises,
          );
        });
      }

      test('says nothing on a picked day without the raise', () {
        final week = RuleWeek.of([
          RuleWeekday(weekday: 5, items: [raised]),
          const RuleWeekday(weekday: 6, items: [metanoia]),
        ]);

        expect(
          week.entriesOn(CoreWeekday.saturday).single.raisesIn(t),
          isEmpty,
        );
      });
    });

    test('an editor lists what is offered, then what the rule holds '
        'besides', () {
      const fasting = RuleItem(
        key: 'fasting',
        type: CoreItemType.check,
        target: 1,
        core: false,
      );

      expect(
        [
          for (final entry in week.entriesWith(const [fasting]))
            (entry.item.key, entry is HeldRuleEntry),
        ],
        [('fasting', false), ('metanoia', true)],
      );
    });

    test('an item with no title of a kind the app does not know is still '
        'named', () {
      const unknown = RuleItem(
        key: 'zz_new_kind',
        type: CoreItemType.check,
        target: 1,
        core: false,
      );

      expect(unknown.tileNameIn(t), 'بند في قانونك');
    });

    test('an item with an empty title and book name takes the next name it '
        'has', () {
      const reading = RuleItem(
        key: 'r_0000abcd',
        type: CoreItemType.count,
        target: 1,
        core: false,
        title: '',
        reading: ReadingSpec(
          book: 'ACT',
          bookName: '',
          fromChapter: 1,
          toChapter: 28,
        ),
      );
      const untitled = RuleItem(
        key: 'c_0000abcd',
        type: CoreItemType.check,
        target: 1,
        core: false,
        title: '',
      );

      expect(
        [
          reading.nameIn(t),
          reading.tileNameIn(t),
          untitled.nameIn(t),
          untitled.tileNameIn(t),
        ],
        ['ACT', 'ACT', 'بند في قانونك', 'بند في قانونك'],
      );
    });
  });
}
