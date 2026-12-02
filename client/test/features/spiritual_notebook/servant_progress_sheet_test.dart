import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/pump_spiritual_notebook.dart';

void main() {
  group('ServantProgressSheet', () {
    testWidgets(
      'displays tree status, streak stats, and clamped level progress bar',
      (tester) async {
        const progress = ProgressSnapshot(
          level: 3,
          part: 2,
          completeDays: 18,
          daysNeeded: 30,
          streak: 12,
          longestStreak: 25,
          tree: TreeSnapshot(
            stage: 4,
            shape: 'young_tree',
            daysOnTree: 18,
            dead: false,
            thirsty: false,
            thirst: TreeThirst(state: TreeThirstState.watered, level: 0),
          ),
        );

        await pumpSpiritualNotebookApp(
          tester,
          Builder(
            builder: (context) => FilledButton(
              onPressed: () => ServantProgressSheet.show(
                context,
                progress: progress,
              ),
              child: const Text('open'),
            ),
          ),
        );

        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();

        expect(find.byKey(ServantProgressSheetKeys.treeCard), findsOneWidget);
        expect(find.byKey(ServantProgressSheetKeys.streakStat), findsOneWidget);
        expect(
          find.byKey(ServantProgressSheetKeys.longestStreakStat),
          findsOneWidget,
        );
        final indicator = tester.widget<LinearProgressIndicator>(
          find.byKey(ServantProgressSheetKeys.levelProgressBar),
        );
        expect(indicator.value, closeTo(0.6, 0.001));
      },
    );
  });
}
