import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'رابعة',
    kind: CoreCohortKind.classCohort,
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
          source.tagInWords(known: const [classCohort, serviceCohort]),
          tag,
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
      expect(week.entries.single.numberInWords, '١٢ لـ ٤٠');
    });

    test('a day has its own items, each at the target of that day', () {
      expect(
        [
          for (final day in [0, 1, 2])
            [for (final entry in week.entriesOn(day)) entry.numberInWords],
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
          week.entriesOn(null).single.daysInWords,
          week.entriesOn(2).single.daysInWords,
        ],
        ['أحد، تلات', null],
      );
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
          HeldRuleEntry.onDay(0, chapters).tileName,
          const OfferedRuleEntry(chapters).tileName,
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

      expect(week.entriesOn(1).single.sourceInWords(), 'قانون المرحلة');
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
            week.entries.single.raisesInWords(known: const [classCohort]),
            raises,
          );
        });
      }

      test('says nothing on a picked day without the raise', () {
        final week = RuleWeek.of([
          RuleWeekday(weekday: 5, items: [raised]),
          const RuleWeekday(weekday: 6, items: [metanoia]),
        ]);

        expect(week.entriesOn(6).single.raisesInWords(), isEmpty);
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

      expect(unknown.tileName, 'بند في قانونك');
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
        [reading.name, reading.tileName, untitled.name, untitled.tileName],
        ['ACT', 'ACT', 'بند في قانونك', 'بند في قانونك'],
      );
    });
  });
}
