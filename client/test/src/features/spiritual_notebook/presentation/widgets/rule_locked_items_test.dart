import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/item_source_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_locked_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  const classSource = ItemSource(
    kind: RuleSource.cohort,
    cohortId: 'cohort-1',
    cohortName: 'رابعة',
    ruleId: 'rule-1',
  );
  const serviceSource = ItemSource(
    kind: RuleSource.cohort,
    cohortId: 'cohort-2',
    cohortName: 'ابتدائي',
    ruleId: 'rule-2',
  );
  const prayer = RuleItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 100,
    core: false,
    source: classSource,
    raisedBy: serviceSource,
  );
  const bible = RuleItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 3,
    core: true,
    source: serviceSource,
  );

  RuleView ruleOf(Map<int, List<RuleItem>> weekdays) => RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    offeredItems: const [],
    weekdays: [
      for (final MapEntry(key: weekday, value: items) in weekdays.entries)
        RuleWeekday(weekday: weekday, items: items),
    ],
  );

  final everyDay = {
    for (int day = 0; day < 7; day++) day: const [prayer, bible],
  };

  String labelOf(WidgetTester tester, Key key) =>
      tester.widget<RuleTag>(find.byKey(key)).label;

  Future<void> pump(
    WidgetTester tester,
    Map<int, List<RuleItem>> weekdays, {
    List<CoreCohort> knownCohorts = const [],
  }) => SpiritualNotebookTestApp.pump(
    tester,
    SingleChildScrollView(
      child: RuleLockedItems(
        rule: ruleOf(weekdays),
        knownCohorts: knownCohorts,
      ),
    ),
  );

  setUpAll(() => initializeDateFormatting('ar_EG'));

  group('RuleLockedItems', () {
    testWidgets('an item keeps its number beside its name', (tester) async {
      await pump(tester, everyDay);

      expect(
        labelOf(tester, RuleLockedItemsKeys.nameFor(prayer.key)),
        prayer.nameIn(t),
      );
      expect(
        labelOf(tester, RuleLockedItemsKeys.targetFor(prayer.key)),
        '×١٠٠',
      );
    });

    testWidgets('an item of some days says which', (tester) async {
      await pump(
        tester,
        const {
          0: [bible],
          2: [bible],
        },
      );

      expect(
        labelOf(tester, RuleLockedItemsKeys.daysFor(bible.key)),
        'أحد، تلات',
      );
    });

    testWidgets('a number that differs is written with its days', (
      tester,
    ) async {
      await pump(
        tester,
        {
          0: const [bible],
          2: [bible.copyWith(target: 7)],
        },
      );

      expect(
        [
          labelOf(tester, RuleLockedItemsKeys.targetFor(bible.key)),
          labelOf(tester, RuleLockedItemsKeys.targetFor(bible.key, 1)),
        ],
        ['٣: أحد', '٧: تلات'],
      );
    });

    testWidgets('where the numbers name the days they are not said again', (
      tester,
    ) async {
      await pump(
        tester,
        {
          0: const [bible],
          2: [bible.copyWith(target: 7)],
        },
      );

      expect(
        find.byKey(RuleLockedItemsKeys.daysFor(bible.key)),
        findsNothing,
      );
    });

    testWidgets('where the rules differ each item names its own, and who '
        'raised it', (tester) async {
      await pump(tester, everyDay);

      expect(
        [
          labelOf(tester, RuleLockedItemsKeys.sourceFor(prayer.key)),
          labelOf(tester, RuleLockedItemsKeys.sourceFor(bible.key)),
          labelOf(tester, RuleLockedItemsKeys.raisedFor(prayer.key)),
        ],
        [
          classSource.tagIn(t),
          serviceSource.tagIn(t),
          prayer.raisedIn(t),
        ],
      );
    });

    testWidgets('where the title names the one rule no item repeats it', (
      tester,
    ) async {
      await pump(
        tester,
        const {
          0: [prayer],
        },
      );

      expect(
        find.byKey(RuleLockedItemsKeys.sourceFor(prayer.key)),
        findsNothing,
      );
    });

    testWidgets('the name of an item is shown locked', (tester) async {
      await pump(tester, everyDay);

      expect(
        tester
            .widget<RuleTag>(
              find.byKey(RuleLockedItemsKeys.nameFor(prayer.key)),
            )
            .isLocked,
        isTrue,
      );
    });

    testWidgets('a reading keeps its chapters', (tester) async {
      const reading = RuleItem(
        key: 'r_0000abcd',
        type: CoreItemType.count,
        target: 1,
        core: false,
        source: classSource,
        reading: ReadingSpec(book: 'ACT', fromChapter: 1, toChapter: 28),
      );

      await pump(
        tester,
        const {
          0: [reading],
        },
      );

      expect(
        find.byKey(RuleLockedItemsKeys.readingFor(reading.key)),
        findsOneWidget,
      );
    });

    testWidgets('a tag says whether the rule is of a class or a service', (
      tester,
    ) async {
      await pump(
        tester,
        everyDay,
        knownCohorts: const [
          CoreCohort(
            id: 'cohort-1',
            ref: 'cls:class-1',
            name: 'رابعة',
            kind: CoreCohortKind.classCohort,
            deleted: false,
          ),
          CoreCohort(
            id: 'cohort-2',
            ref: 'svc:service-1',
            name: 'ابتدائي',
            kind: CoreCohortKind.service,
            deleted: false,
          ),
        ],
      );

      expect(
        [
          labelOf(tester, RuleLockedItemsKeys.sourceFor(prayer.key)),
          labelOf(tester, RuleLockedItemsKeys.sourceFor(bible.key)),
        ],
        ['من قانون الفصل', 'من قانون الخدمة'],
      );
    });

    testWidgets('an item of different rules on different days keeps both', (
      tester,
    ) async {
      const otherClassSource = ItemSource(
        kind: RuleSource.cohort,
        cohortId: 'cohort-3',
        cohortName: 'خامسة',
        ruleId: 'rule-3',
      );
      const twoClasses = [
        CoreCohort(
          id: 'cohort-1',
          ref: 'cls:class-1',
          name: 'رابعة',
          kind: CoreCohortKind.classCohort,
          deleted: false,
        ),
        CoreCohort(
          id: 'cohort-3',
          ref: 'cls:class-3',
          name: 'خامسة',
          kind: CoreCohortKind.classCohort,
          deleted: false,
        ),
      ];

      await pump(
        tester,
        {
          0: const [prayer],
          2: [prayer.copyWith(source: otherClassSource)],
        },
        knownCohorts: twoClasses,
      );

      expect(
        [
          for (final index in [0, 1])
            labelOf(
              tester,
              RuleLockedItemsKeys.sourceFor(prayer.key, index),
            ),
        ],
        ['من قانون الفصل: أحد', 'من قانون الفصل: تلات'],
      );
    });

    testWidgets('a long item fits a narrow phone with large text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pump(
        tester,
        {
          0: const [prayer, bible],
          2: [prayer, bible.copyWith(target: 7)],
          4: const [prayer],
        },
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('they say why they are locked', (tester) async {
      await pump(tester, everyDay);

      expect(
        tester.widget<Text>(find.byKey(RuleLockedItemsKeys.whyLocked)).data,
        'بتتغير من قانون الفصل أو الخدمة، مش من هنا.',
      );
    });
  });
}
