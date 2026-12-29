import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  const levelName = 'المستوى التاني';
  const tree = TreeInput(stage: TreeStage.young, thirst: Thirst.watered);

  ProgressSnapshot progressOf({
    int streak = 5,
    TreeThirstState thirst = TreeThirstState.watered,
  }) => ProgressSnapshot(
    streak: streak,
    longestStreak: streak,
    level: 2,
    part: 1,
    completeDays: 4,
    daysNeeded: 120,
    tree: TreeSnapshot(
      stage: 9,
      shape: 'young_tree',
      daysOnTree: 4,
      thirst: TreeThirst(level: 0, state: thirst),
      thirsty: false,
      dead: false,
    ),
  );

  Future<void> pumpHeader(
    WidgetTester tester, {
    ProgressSnapshot? progress,
    int waterCount = 3,
    int waterDone = 1,
    String dayName = 'النهارده',
    ValueChanged<ProgressSnapshot>? onOpenProgress,
  }) => SpiritualNotebookTestApp.pump(
    tester,
    ServantNotebookHeader(
      tree: tree,
      progress: progress ?? progressOf(),
      levelName: levelName,
      dayName: dayName,
      water: [
        for (int i = 0; i < waterCount; i++)
          DayItem(
            key: 'item_$i',
            type: CoreItemType.check,
            target: 1,
            value: i < waterDone ? 1 : 0,
            core: true,
          ),
      ],
      onOpenProgress: onOpenProgress,
    ),
    disableAnimations: true,
  );

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  group('ServantNotebookHeader', () {
    testWidgets("tells how much of today's water is left", (tester) async {
      await pumpHeader(tester);

      expect(
        textOf(tester, ServantNotebookHeaderKeys.status),
        'فاضل ٢ من مية النهارده',
      );
    });

    testWidgets('says the tree drank once all the water is in', (
      tester,
    ) async {
      await pumpHeader(tester, waterDone: 3);

      expect(
        textOf(tester, ServantNotebookHeaderKeys.status),
        'شجرتك شربت النهارده',
      );
    });

    testWidgets('another day tells what is left of its own water', (
      tester,
    ) async {
      await pumpHeader(tester, dayName: 'امبارح');

      expect(
        textOf(tester, ServantNotebookHeaderKeys.status),
        'فاضل ٢ من مية امبارح',
      );
    });

    testWidgets("a day without water tells the tree's thirst", (tester) async {
      await pumpHeader(
        tester,
        progress: progressOf(thirst: TreeThirstState.wilting),
        waterCount: 0,
        waterDone: 0,
      );

      expect(
        textOf(tester, ServantNotebookHeaderKeys.status),
        'بتذبل',
      );
    });

    testWidgets('names the stage of the tree', (tester) async {
      await pumpHeader(tester);

      expect(
        textOf(tester, ServantNotebookHeaderKeys.stage),
        '${NotebookItemCatalog.treeShapeLabel(t, 'young_tree')} · المرحلة ٩',
      );
    });

    testWidgets('counts the streak in Arabic', (tester) async {
      await pumpHeader(tester);

      expect(
        textOf(tester, ServantNotebookHeaderKeys.streak),
        '٥ أيام ورا بعض',
      );
    });

    testWidgets('shows no streak before the first full day', (tester) async {
      await pumpHeader(tester, progress: progressOf(streak: 0));

      expect(find.byKey(ServantNotebookHeaderKeys.streak), findsNothing);
    });

    testWidgets('shows the level and its part', (tester) async {
      await pumpHeader(tester);

      expect(
        textOf(tester, ServantNotebookHeaderKeys.level),
        '$levelName، ج١',
      );
    });

    testWidgets('a tap on the level opens the progress', (tester) async {
      final opened = <ProgressSnapshot>[];
      final progress = progressOf();
      await pumpHeader(tester, progress: progress, onOpenProgress: opened.add);

      await tester.tap(find.byKey(ServantNotebookHeaderKeys.progressBar));
      await tester.pump();

      expect(opened, [progress]);
    });

    testWidgets('a tap on the tree or its stage opens the progress', (
      tester,
    ) async {
      final opened = <ProgressSnapshot>[];
      final progress = progressOf();
      await pumpHeader(tester, progress: progress, onOpenProgress: opened.add);

      await tester.tap(find.byKey(ServantNotebookHeaderKeys.tree));
      await tester.tap(find.byKey(ServantNotebookHeaderKeys.stage));
      await tester.pump();

      expect(opened, [progress, progress]);
    });

    testWidgets('the tree tells a screen reader it opens the progress', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpHeader(tester, onOpenProgress: (_) {});

      expect(
        tester.getSemantics(find.byKey(ServantNotebookHeaderKeys.tree)),
        isSemantics(
          isButton: true,
          hasTapAction: true,
          hint: 'اضغط لعرض تفاصيل شجرتك ومستواك',
        ),
      );
      handle.dispose();
    });

    testWidgets("the tree writes its labels in the app's font", (
      tester,
    ) async {
      await pumpHeader(tester);

      final context = tester.element(
        find.byKey(ServantNotebookHeaderKeys.tree),
      );
      final labelStyle = tester
          .widget<LivingTree>(
            find.descendant(
              of: find.byKey(ServantNotebookHeaderKeys.tree),
              matching: find.byType(LivingTree),
            ),
          )
          .labelStyle;
      expect(
        labelStyle.fontFamily,
        TextTheme.of(context).labelMedium?.fontFamily,
      );
      expect(labelStyle.color, SpiritualNotebookColors.of(context).success);
    });
  });
}
