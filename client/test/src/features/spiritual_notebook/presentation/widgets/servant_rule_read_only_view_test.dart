import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_day_strip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_rule_read_only_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  const metanoia = RuleItem(
    key: 'metanoia',
    type: CoreItemType.count,
    target: 10,
    core: false,
  );
  final rule = RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    offeredItems: const [],
    weekdays: [
      for (int day = 0; day < DateTime.daysPerWeek; day++)
        RuleWeekday(weekday: day, items: [prime, if (day == 3) metanoia]),
    ],
  );
  const wednesdayOnly = RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    offeredItems: [],
    weekdays: [
      RuleWeekday(weekday: 3, items: [metanoia]),
    ],
  );
  const noItem = RuleView(
    source: RuleSource.program,
    setByKind: 'program',
    weekdays: [],
    offeredItems: [],
  );

  Future<void> pump(WidgetTester tester, RuleView rule, {ThemeData? theme}) {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    return SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: ServantRuleReadOnlyView(weekdays: rule.weekdays),
      ),
      theme: theme,
    );
  }

  Future<void> pick(WidgetTester tester, Key chip) async {
    await tester.tap(find.byKey(chip));
    await tester.pumpAndSettle();
  }

  group('ServantRuleReadOnlyView', () {
    testWidgets('an item of every day is written once', (tester) async {
      await pump(tester, rule);

      expect(find.byKey(RuleEntryTileKeys.tileFor(prime.key)), findsOneWidget);
    });

    testWidgets('a day picked in the strip shows only what it has', (
      tester,
    ) async {
      await pump(tester, rule);

      await pick(tester, RuleDayStripKeys.dayFor(CoreWeekday.sunday));

      expect(find.byKey(RuleEntryTileKeys.tileFor(prime.key)), findsOneWidget);
      expect(find.byKey(RuleEntryTileKeys.tileFor(metanoia.key)), findsNothing);
    });

    testWidgets('the whole week picked after a day shows every item again', (
      tester,
    ) async {
      await pump(tester, rule);
      await pick(tester, RuleDayStripKeys.dayFor(CoreWeekday.sunday));

      await pick(tester, RuleDayStripKeys.all);

      expect(
        find.byKey(RuleEntryTileKeys.tileFor(metanoia.key)),
        findsOneWidget,
      );
    });

    testWidgets('a rule with no item says so', (tester) async {
      await pump(tester, noItem);

      expect(find.byKey(ServantRuleReadOnlyViewKeys.empty), findsOneWidget);
    });

    testWidgets('a day with no item says so', (tester) async {
      await pump(tester, wednesdayOnly);

      await pick(tester, RuleDayStripKeys.dayFor(CoreWeekday.sunday));

      expect(find.byKey(ServantRuleReadOnlyViewKeys.empty), findsOneWidget);
    });

    testWidgets('another rule arriving shows its whole week, not the day '
        'picked in the old one', (tester) async {
      await pump(tester, rule);
      await pick(tester, RuleDayStripKeys.dayFor(CoreWeekday.sunday));

      await pump(tester, wednesdayOnly);

      expect(
        find.byKey(RuleEntryTileKeys.tileFor(metanoia.key)),
        findsOneWidget,
      );
    });

    testWidgets('the same rule read again keeps the picked day', (
      tester,
    ) async {
      await pump(tester, rule);
      await pick(tester, RuleDayStripKeys.dayFor(CoreWeekday.sunday));

      await pump(
        tester,
        RuleView(
          source: rule.source,
          setByKind: rule.setByKind,
          offeredItems: const [],
          weekdays: [...rule.weekdays],
        ),
      );

      expect(find.byKey(RuleEntryTileKeys.tileFor(metanoia.key)), findsNothing);
    });

    for (final dark in [false, true]) {
      testWidgets(
        'what says there is no item reads on the page '
        '(${dark ? 'dark' : 'light'})',
        (tester) async {
          await pump(
            tester,
            noItem,
            theme: NotebookContrast.appTheme(dark: dark),
          );

          final text = find.byKey(ServantRuleReadOnlyViewKeys.empty);

          expect(
            NotebookContrast.textColorOf(
              tester,
              text,
            ).contrastAgainst(NotebookContrast.surfaceUnder(tester, text)),
            greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          );
        },
      );
    }
  });
}
