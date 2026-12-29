import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/item_source_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_view_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

/// How a rule, an item of it or an item of a day says where it comes from.
void main() {
  const classCohort = CoreCohort(
    id: 'class-1',
    ref: 'cls:1',
    name: 'رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const serviceCohort = CoreCohort(
    id: 'service-1',
    ref: 'svc:1',
    name: 'ثانوي',
    kind: CoreCohortKind.service,
    deleted: false,
  );
  const known = [classCohort, serviceCohort];

  ItemSource cohortSource(String id, String name, {String? setByName}) =>
      ItemSource(
        kind: RuleSource.cohort,
        cohortId: id,
        cohortName: name,
        ruleId: 'rule-$id',
        setByName: setByName,
      );

  group('ItemSource', () {
    test("a class's rule names the class", () {
      expect(
        cohortSource(
          classCohort.id,
          classCohort.name,
        ).originIn(t, known: known),
        'من قانون فصل ${classCohort.name}',
      );
    });

    test("a service's rule names the service, never «قانون الفصل»", () {
      expect(
        cohortSource(
          serviceCohort.id,
          serviceCohort.name,
        ).originIn(t, known: known),
        'من قانون خدمة ${serviceCohort.name}',
      );
    });

    test('a cohort the app does not know is named without its kind', () {
      expect(
        cohortSource('elsewhere', 'إعدادي').originIn(t, known: known),
        'من قانون إعدادي',
      );
    });

    test('a class whose name already says «فصل» does not say it twice', () {
      const named = CoreCohort(
        id: 'class-2',
        ref: 'cls:2',
        name: 'فصل خامسة',
        kind: CoreCohortKind.classCohort,
        deleted: false,
      );

      expect(
        cohortSource(named.id, named.name).originIn(t, known: const [named]),
        'من قانون ${named.name}',
      );
    });

    test('a service whose name already says «خدمة» does not say it twice', () {
      const named = CoreCohort(
        id: 'service-2',
        ref: 'svc:2',
        name: 'خدمة ثانوي',
        kind: CoreCohortKind.service,
        deleted: false,
      );

      expect(
        cohortSource(named.id, named.name).originIn(t, known: const [named]),
        'من قانون ${named.name}',
      );
    });

    test("a class's or service's rule is named as the rule that runs", () {
      expect(
        [
          cohortSource(
            classCohort.id,
            classCohort.name,
          ).ruleNameIn(t, known: known),
          cohortSource(
            serviceCohort.id,
            serviceCohort.name,
          ).ruleNameIn(t, known: known),
          const ItemSource(kind: RuleSource.personal).ruleNameIn(t),
        ],
        [
          'قانون فصل ${classCohort.name}',
          'قانون خدمة ${serviceCohort.name}',
          null,
        ],
      );
    });

    test('a cohort with no name falls back to a neutral label', () {
      expect(
        cohortSource(classCohort.id, '').originIn(t, known: known),
        'من قانون جماعي',
      );
    });

    test('a personal or a default rule takes its own label', () {
      expect(
        [
          const ItemSource(kind: RuleSource.personal).originIn(t),
          const ItemSource(kind: RuleSource.program).originIn(t),
        ],
        [
          'قانون شخصي',
          'قانون المرحلة الافتراضي',
        ],
      );
    });

    test('who set it shows only when the Core names him', () {
      expect(
        [
          cohortSource(classCohort.id, classCohort.name).setByIn(t),
          cohortSource(
            classCohort.id,
            classCohort.name,
            setByName: '',
          ).setByIn(t),
          cohortSource(
            classCohort.id,
            classCohort.name,
            setByName: 'أبونا بيشوي',
          ).setByIn(t),
        ],
        [null, null, 'حطّه أبونا بيشوي'],
      );
    });

    test('its line puts where it comes from before who set it', () {
      expect(
        cohortSource(
          classCohort.id,
          classCohort.name,
          setByName: 'أبونا بيشوي',
        ).lineIn(t, known: known),
        'من قانون فصل ${classCohort.name}، حطّه أبونا بيشوي',
      );
    });

    test('in the notebook it names who set it, else where it comes from', () {
      expect(
        [
          cohortSource(
            serviceCohort.id,
            serviceCohort.name,
            setByName: 'أبونا',
          ).briefIn(t),
          cohortSource(serviceCohort.id, serviceCohort.name).briefIn(t),
        ],
        ['من أبونا', 'من قانون ${serviceCohort.name}'],
      );
    });
  });

  group('RuleView', () {
    const replaceSource = ItemSource(
      kind: RuleSource.cohort,
      cohortId: 'class-1',
      cohortName: 'رابعة',
      ruleId: 'replace-1',
    );
    const addSource = ItemSource(
      kind: RuleSource.cohort,
      cohortId: 'service-1',
      cohortName: 'ثانوي',
      ruleId: 'add-1',
    );
    RuleItem item(String key, ItemSource? source) => RuleItem(
      key: key,
      type: CoreItemType.check,
      target: 1,
      core: false,
      source: source,
    );
    final rule = RuleView(
      source: RuleSource.program,
      setByKind: 'program',
      fullRuleSource: replaceSource,
      offeredItems: const [],
      weekdays: [
        RuleWeekday(
          weekday: 0,
          items: [
            item('prayer_prime', replaceSource),
            item('c_00000001', addSource),
            item('c_00000002', addSource),
          ],
        ),
        RuleWeekday(
          weekday: 1,
          items: [
            item('prayer_prime', replaceSource),
            item('c_00000001', addSource),
          ],
        ),
      ],
    );

    test(
      'the added items are those of the rules on top, each counted once',
      () {
        expect(rule.addedItemsCount, 2);
      },
    );

    test('its line says where the full rule comes from and what is added', () {
      expect(
        rule.summaryIn(t, known: known),
        'من قانون فصل ${classCohort.name}، وبندين زيادة',
      );
    });

    test('a rule from a Core that does not say where it comes from takes '
        'its own source', () {
      const plain = RuleView(
        source: RuleSource.personal,
        setByKind: 'account',
        weekdays: [],
        offeredItems: [],
      );

      expect(
        plain.summaryIn(t),
        'قانون شخصي',
      );
    });

    test("a person's own part leaves out what a class or service puts in", () {
      const own = ItemSource(kind: RuleSource.personal);
      final mixed = RuleView(
        source: RuleSource.personal,
        setByKind: 'account',
        offeredItems: const [],
        weekdays: [
          RuleWeekday(
            weekday: 0,
            items: [item('prayer_prime', own), item('c_00000001', addSource)],
          ),
        ],
      );

      expect(
        [
          for (final day in mixed.ownPart.weekdays)
            [for (final held in day.items) held.key],
        ],
        [
          ['prayer_prime'],
          ...List.filled(DateTime.daysPerWeek - 1, <String>[]),
        ],
      );
    });
    test("with a class's `replace` rule as his full rule, his own part starts "
        "from the program's items on every day", () {
      const offered = RuleItem(
        key: 'prayer_prime',
        type: CoreItemType.check,
        target: 1,
        core: true,
      );
      final replaced = RuleView(
        source: rule.source,
        setByKind: rule.setByKind,
        fullRuleSource: replaceSource,
        offeredItems: const [offered],
        weekdays: rule.weekdays,
      );

      expect(
        [
          for (final day in replaced.ownPart.weekdays)
            [for (final held in day.items) held.key],
        ],
        List.filled(7, [offered.key]),
      );
    });

    test("with a class's `replace` rule as his full rule, saving his own "
        'says it takes over', () {
      expect(
        rule.ownRuleTakesOverIn(t, known: known),
        'قانون فصل ${classCohort.name} هو اللي ماشي دلوقتي. لو حفظت قانون '
        'شخصي، هيبقى هو اللي ماشي.',
      );
    });

    test('with his own or the default rule, saving his own says nothing', () {
      const plain = RuleView(
        source: RuleSource.program,
        setByKind: 'program',
        fullRuleSource: ItemSource(kind: RuleSource.program),
        weekdays: [],
        offeredItems: [],
      );

      expect(plain.ownRuleTakesOverIn(t, known: known), isNull);
    });
  });

  group('DayItem', () {
    DayItem dayItem({
      String key = 'bible',
      String? title,
      ReadingSpec? reading,
    }) => DayItem(
      key: key,
      type: CoreItemType.count,
      target: 1,
      value: 0,
      core: false,
      title: title,
      reading: reading,
    );

    test('a free item is called by its title', () {
      expect(
        dayItem(key: 'c_00000001', title: 'زيارة مريض').nameIn(t),
        'زيارة مريض',
      );
    });

    test("a reading is called by its book and the day's chapter", () {
      expect(
        dayItem(
          key: 'r_00000001',
          reading: const ReadingSpec(
            book: 'ACT',
            bookName: 'أعمال الرسل',
            fromChapter: 3,
            toChapter: 3,
          ),
        ).nameIn(t),
        'أعمال الرسل ٣',
      );
    });

    test("a reading of several chapters says the day's first and last", () {
      expect(
        dayItem(
          key: 'r_00000001',
          reading: const ReadingSpec(
            book: 'ACT',
            bookName: 'أعمال الرسل',
            fromChapter: 3,
            toChapter: 4,
          ),
        ).nameIn(t),
        'أعمال الرسل ٣ لحد ٤',
      );
    });

    test("a program item is called by the program's name for it", () {
      expect(dayItem().nameIn(t), NotebookItemCatalog.labelFor(t, 'bible'));
    });
  });
}
