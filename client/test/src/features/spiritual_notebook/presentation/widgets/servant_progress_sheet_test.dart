import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_streak_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_card_progress_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_tree_status_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantProgressSheet', () {
    const tree = TreeSnapshot(
      stage: 4,
      shape: 'young_tree',
      daysOnTree: 18,
      dead: false,
      thirsty: false,
      thirst: TreeThirst(state: TreeThirstState.watered, level: 0),
    );

    ProgressSnapshot progressOf({
      required int completeDays,
      required int daysNeeded,
      int streak = 12,
    }) => ProgressSnapshot(
      level: 3,
      part: 2,
      completeDays: completeDays,
      daysNeeded: daysNeeded,
      streak: streak,
      longestStreak: 25,
      tree: tree,
    );

    Future<void> pumpSheet(
      WidgetTester tester,
      ProgressSnapshot progress, {
      String? levelName,
      ProgramStreakDef? streak,
      ThemeData? theme,
    }) => SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: ServantProgressSheet(
          progress: progress,
          levelName: levelName,
          streak: streak,
        ),
      ),
      theme: theme,
    );

    double barValue(WidgetTester tester) => tester
        .widget<ServantCardProgressBar>(
          find.byKey(ServantProgressSheetKeys.levelProgressBar),
        )
        .value;

    testWidgets('shows the tree and both streaks', (tester) async {
      await pumpSheet(tester, progressOf(completeDays: 18, daysNeeded: 30));

      expect(find.byKey(ServantProgressSheetKeys.treeCard), findsOneWidget);
      expect(find.byKey(ServantProgressSheetKeys.streakStat), findsOneWidget);
      expect(
        find.byKey(ServantProgressSheetKeys.longestStreakStat),
        findsOneWidget,
      );
    });

    testWidgets("the tree card draws the Core's tree", (tester) async {
      await pumpSheet(tester, progressOf(completeDays: 18, daysNeeded: 30));

      final drawn = tester.widget<LivingTree>(
        find.descendant(
          of: find.byKey(ServantTreeStatusCardKeys.tree),
          matching: find.byType(LivingTree),
        ),
      );
      expect(
        (drawn.stage, drawn.thirst),
        (TreeStage.young, Thirst.watered),
      );
    });

    testWidgets('a thirsty tree says by which Cairo day it must be watered', (
      tester,
    ) async {
      final thirsty = ProgressSnapshot(
        level: 1,
        part: 1,
        completeDays: 0,
        daysNeeded: 120,
        streak: 0,
        longestStreak: 0,
        tree: TreeSnapshot(
          stage: 2,
          daysOnTree: 3,
          dead: false,
          thirsty: true,
          thirst: TreeThirst(
            state: TreeThirstState.thirsty,
            level: 3,
            // 23:00 UTC is already the next day in Cairo.
            diesAt: DateTime.utc(2026, 12, 3, 23),
          ),
        ),
      );
      await pumpSheet(tester, thirsty);

      final diesOn = tester.widget<Text>(
        find.byKey(ServantTreeStatusCardKeys.diesOn),
      );
      expect(diesOn.data, contains('2026-12-04'.leftToRightDate));
    });

    testWidgets('the level bar fills by complete days out of those needed', (
      tester,
    ) async {
      const completeDays = 18;
      const daysNeeded = 30;
      await pumpSheet(
        tester,
        progressOf(completeDays: completeDays, daysNeeded: daysNeeded),
      );

      expect(barValue(tester), closeTo(completeDays / daysNeeded, 0.001));
    });

    testWidgets('more complete days than needed fill the bar, no further', (
      tester,
    ) async {
      await pumpSheet(tester, progressOf(completeDays: 40, daysNeeded: 30));

      expect(barValue(tester), 1.0);
    });

    for (final dark in [false, true]) {
      testWidgets(
        'the level bar fills in a colour that shows on its card and its '
        'track (${dark ? 'dark' : 'light'})',
        (tester) async {
          await pumpSheet(
            tester,
            progressOf(completeDays: 18, daysNeeded: 30),
            theme: NotebookContrast.appTheme(dark: dark),
          );

          final bar = find.descendant(
            of: find.byKey(ServantProgressSheetKeys.levelProgressBar),
            matching: find.byType(LinearProgressIndicator),
          );
          final (:fill, :track) = NotebookContrast.barColorsOf(tester, bar);
          expect(
            fill.contrastAgainst(NotebookContrast.surfaceUnder(tester, bar)),
            greaterThanOrEqualTo(NotebookContrast.forGraphics),
          );
          expect(
            fill.contrastAgainst(track),
            greaterThanOrEqualTo(NotebookContrast.forGraphics),
          );
        },
      );
    }

    testWidgets('a part that needs no days shows an empty bar', (tester) async {
      await pumpSheet(tester, progressOf(completeDays: 5, daysNeeded: 0));

      expect(barValue(tester), 0.0);
    });

    testWidgets('the level title uses the program name of the level', (
      tester,
    ) async {
      const levelName = 'المستوى التالت';
      await pumpSheet(
        tester,
        progressOf(completeDays: 1, daysNeeded: 30),
        levelName: levelName,
      );

      final title = tester.widget<Text>(
        find.byKey(ServantProgressSheetKeys.levelTitle),
      );
      expect(title.data, startsWith(levelName));
    });

    testWidgets("shows the program's next streak milestone", (tester) async {
      const streak = ProgramStreakDef(
        countedItems: ['prayer_prime'],
        firstMilestones: [5, 15, 25],
        milestoneEvery: 10,
      );
      // Past the first milestones (25), the next comes every 10 days: 35.
      final progress = progressOf(streak: 27, completeDays: 1, daysNeeded: 30);
      await pumpSheet(tester, progress, streak: streak);

      final next = tester.widget<Text>(
        find.byKey(ServantProgressSheetKeys.nextMilestone),
      );
      expect(next.data, contains(35.inArabicDigits));
      expect(find.byKey(ServantProgressSheetKeys.countedItems), findsOneWidget);
    });
  });
}
