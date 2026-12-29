import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/painters/dashed_tile_border_painter.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const jesusPrayer = RuleItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 100,
    core: false,
    ownTarget: 50,
    source: ItemSource(kind: RuleSource.program),
    raisedBy: ItemSource(kind: RuleSource.cohort, cohortName: 'رابعة'),
  );
  const metanoia = RuleItem(
    key: 'metanoia',
    type: CoreItemType.check,
    target: 1,
    core: false,
  );
  final week = RuleWeek.of(const [
    RuleWeekday(weekday: 0, items: [jesusPrayer, metanoia]),
  ]);

  Color colorOf(WidgetTester tester, Key key) =>
      NotebookContrast.textColorOf(tester, find.byKey(key));

  Color iconColorUnder(WidgetTester tester, Key key) =>
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byKey(key),
              matching: find.byType(Icon),
            ),
          )
          .color ??
      Colors.transparent;

  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';

    testWidgets('every line of a counted tile in the rule reads ($theme)', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleEntryTile(entry: week.entries.first, isReadOnly: false),
        theme: NotebookContrast.appTheme(dark: dark),
      );
      final surface = NotebookContrast.surfaceUnder(
        tester,
        find.byKey(RuleEntryTileKeys.nameFor(jesusPrayer.key)),
      );

      for (final key in [
        RuleEntryTileKeys.numberFor(jesusPrayer.key),
        RuleEntryTileKeys.nameFor(jesusPrayer.key),
        RuleEntryTileKeys.daysFor(jesusPrayer.key),
        RuleEntryTileKeys.raisedFor(jesusPrayer.key),
      ]) {
        expect(
          colorOf(tester, key).contrastAgainst(surface),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          reason: '$key',
        );
      }
    });

    testWidgets('the icon of a tile in the rule shows ($theme)', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleEntryTile(entry: week.entries.last, isReadOnly: false),
        theme: NotebookContrast.appTheme(dark: dark),
      );
      final surface = NotebookContrast.surfaceUnder(
        tester,
        find.byKey(RuleEntryTileKeys.nameFor(metanoia.key)),
      );

      expect(
        iconColorUnder(
          tester,
          RuleEntryTileKeys.tileFor(metanoia.key),
        ).contrastAgainst(surface),
        greaterThanOrEqualTo(NotebookContrast.forGraphics),
      );
    });

    testWidgets('a tile not in the rule reads on the page ($theme)', (
      tester,
    ) async {
      final appTheme = NotebookContrast.appTheme(dark: dark);
      await SpiritualNotebookTestApp.pump(
        tester,
        const RuleEntryTile(
          entry: OfferedRuleEntry(metanoia),
          isReadOnly: false,
        ),
        theme: appTheme,
      );
      final border = tester.widget<CustomPaint>(
        find.byKey(RuleTileKeys.border),
      );
      final page = appTheme.scaffoldBackgroundColor;

      expect(
        colorOf(
          tester,
          RuleEntryTileKeys.nameFor(metanoia.key),
        ).contrastAgainst(page),
        greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
      );
      expect(
        iconColorUnder(
          tester,
          RuleEntryTileKeys.tileFor(metanoia.key),
        ).contrastAgainst(page),
        greaterThanOrEqualTo(NotebookContrast.forGraphics),
      );
      expect(
        (border.foregroundPainter as DashedTileBorderPainter?)?.color
            .contrastAgainst(page),
        greaterThanOrEqualTo(NotebookContrast.forGraphics),
      );
    });

    testWidgets('the tag of a tile reads ($theme)', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const Center(child: RuleTag(label: 'قانون المرحلة')),
        theme: NotebookContrast.appTheme(dark: dark),
      );
      final box = tester.widget<DecoratedBox>(
        find.byKey(SpiritualNotebookTagKeys.self),
      );
      final fill =
          (box.decoration as ShapeDecoration).color ?? Colors.transparent;

      expect(
        colorOf(tester, SpiritualNotebookTagKeys.label).contrastAgainst(fill),
        greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
      );
    });
  }
}
