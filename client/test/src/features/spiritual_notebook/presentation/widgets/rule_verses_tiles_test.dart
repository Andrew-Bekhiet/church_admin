import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_locked_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_rule_read_only_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const today = CairoDay(year: 2026, month: 12, day: 27);
  const split = RuleItem(
    key: 'v_0a0b0c0d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'إنجيل متى ٥، ٤ آيات في اليوم',
    verses: SplitVerses(
      book: 'MAT',
      bookName: 'إنجيل متى',
      chapter: 5,
      perDay: 4,
      message: 'اقرا بهدوء',
      lastDay: '2027-01-12',
    ),
  );
  const byDay = RuleItem(
    key: 'v_1a1b1c1d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'آيات',
    verses: DatedVerses(
      days: [
        DatedPassage(
          date: '2026-12-30',
          book: 'PSA',
          bookName: 'مزمور',
          chapter: 23,
          fromVerse: 1,
          toVerse: 3,
        ),
      ],
    ),
  );
  const unknown = RuleItem(
    key: 'v_2a2b2c2d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'آيات الأسبوع',
    verses: UnknownVerses({'mode': 'by_week'}),
  );
  const visit = RuleItem(
    key: 'c_0a1b2c3d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'زيارة مريض',
  );

  List<HeldRuleEntry> entries(List<RuleItem> items) => [
    for (final item in items) HeldRuleEntry.onDay(CoreWeekday.sunday, item),
  ];

  RuleView lockedRuleWith(List<RuleItem> items) => RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    offeredItems: const [],
    weekdays: [
      RuleWeekday(
        weekday: 0,
        items: [
          for (final item in items)
            item.copyWith(
              source: const ItemSource(
                kind: RuleSource.cohort,
                cohortName: 'رابعة',
              ),
            ),
        ],
      ),
    ],
  );

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  String tagOf(WidgetTester tester, Key key) =>
      tester.widget<RuleTag>(find.byKey(key)).label;

  setUpAll(() => initializeDateFormatting('ar_EG'));

  group('The tile of a verses item', () {
    Future<void> pumpRead(WidgetTester tester, List<RuleItem> items) =>
        SpiritualNotebookTestApp.pump(
          tester,
          SingleChildScrollView(
            child: RuleSectionsView.readOnly(
              entries: entries(items),
              today: today,
            ),
          ),
        );

    testWidgets('names the verses and says the pace and the last day', (
      tester,
    ) async {
      await pumpRead(tester, const [split]);

      expect(
        (
          textOf(tester, RuleEntryTileKeys.nameFor(split.key)),
          textOf(tester, RuleEntryTileKeys.versesFor(split.key)),
        ),
        ('إنجيل متى ٥', '٤ آيات في اليوم، لحد ١٢ يناير ٢٠٢٧'),
      );
    });

    testWidgets('chosen by day counts the dates and names the next', (
      tester,
    ) async {
      await pumpRead(tester, const [byDay]);

      expect(
        (
          textOf(tester, RuleEntryTileKeys.nameFor(byDay.key)),
          textOf(tester, RuleEntryTileKeys.versesFor(byDay.key)),
        ),
        ('مزمور ٢٣', 'يوم واحد، الجاي ٣٠ ديسمبر'),
      );
    });

    testWidgets('of an unknown mode shows its title alone', (tester) async {
      await pumpRead(tester, const [unknown]);

      expect(
        textOf(tester, RuleEntryTileKeys.nameFor(unknown.key)),
        'آيات الأسبوع',
      );
      expect(
        find.byKey(RuleEntryTileKeys.versesFor(unknown.key)),
        findsNothing,
      );
    });

    testWidgets('of another item has no line of verses', (tester) async {
      await pumpRead(tester, const [visit]);

      expect(find.byKey(RuleEntryTileKeys.versesFor(visit.key)), findsNothing);
    });

    testWidgets('on a rule that is edited says the same', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        SingleChildScrollView(
          child: RuleSectionsView(
            entries: entries(const [split]),
            onTap: (_) {},
            today: today,
          ),
        ),
      );

      expect(
        textOf(tester, RuleEntryTileKeys.versesFor(split.key)),
        '٤ آيات في اليوم، لحد ١٢ يناير ٢٠٢٧',
      );
    });
  });

  testWidgets('a rule read by day names the next date from the day it is '
      'given', (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const SingleChildScrollView(
        child: ServantRuleReadOnlyView(
          weekdays: [
            RuleWeekday(weekday: 3, items: [byDay]),
          ],
          today: CairoDay(year: 2026, month: 12, day: 31),
        ),
      ),
    );

    expect(
      textOf(tester, RuleEntryTileKeys.versesFor(byDay.key)),
      'يوم واحد، مفيش أيام جاية',
    );
  });

  testWidgets('a verses item locked from a class reads as its tile does', (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: RuleLockedItems(
          rule: lockedRuleWith(const [split]),
          knownCohorts: const [],
          today: today,
        ),
      ),
    );

    expect(
      (
        tagOf(tester, RuleLockedItemsKeys.nameFor(split.key)),
        tagOf(tester, RuleLockedItemsKeys.versesFor(split.key)),
      ),
      ('إنجيل متى ٥', '٤ آيات في اليوم، لحد ١٢ يناير ٢٠٢٧'),
    );
  });

  testWidgets("the sheet of a verses item is headed by its verses", (
    tester,
  ) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      RuleItemSheet(entry: HeldRuleEntry.onDay(CoreWeekday.sunday, byDay)),
    );

    expect(textOf(tester, RuleItemSheetKeys.name), 'مزمور ٢٣');
  });

  for (final dark in [false, true]) {
    testWidgets('verses in a rule fit 320 wide with text twice the size, '
        'dark: $dark', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 2400)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await SpiritualNotebookTestApp.pump(
        tester,
        SingleChildScrollView(
          child: Column(
            children: [
              RuleSectionsView.readOnly(
                entries: entries(const [split, byDay, unknown]),
                today: today,
              ),
              RuleLockedItems(
                rule: lockedRuleWith(const [split, byDay]),
                knownCohorts: const [],
                today: today,
              ),
            ],
          ),
        ),
        theme: NotebookContrast.appTheme(dark: dark),
      );

      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }
}
