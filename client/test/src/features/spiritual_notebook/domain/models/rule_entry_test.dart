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
      expect(week.entries.single.numberInWords(null), '١٢ لـ ٤٠');
    });

    test("on a day it says that day's target", () {
      expect(week.entries.single.numberInWords(2), '٤٠');
    });

    test('an item the rule does not have says no source', () {
      const offered = RuleEntry(
        item: RuleItem(
          key: 'fasting',
          type: CoreItemType.check,
          target: 1,
          core: false,
          source: ItemSource(kind: RuleSource.program),
        ),
      );

      expect(offered.sourceInWords(null), isNull);
    });

    test('it is shown on a day that has it and on no other', () {
      expect(
        [
          for (final day in [0, 1, 2, null]) week.entries.single.isShownOn(day),
        ],
        [true, false, true, true],
      );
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
            (entry.item.key, entry.isInRule),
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
