import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantLevelDialog', () {
    testWidgets('saving untouched keeps his current level and part', (
      tester,
    ) async {
      LevelChoice? choice;
      await SpiritualNotebookTestApp.pump(
        tester,
        Builder(
          builder: (context) => FilledButton(
            onPressed: () async {
              choice = await ServantLevelDialog.show(
                context,
                levels: const ProgramLevelsDef(
                  count: 4,
                  partsPerLevel: 2,
                  daysPerPart: 120,
                  names: [],
                ),
                current: const LevelChoice(level: 3, part: 2),
              );
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ServantLevelDialogKeys.saveButton));
      await tester.pumpAndSettle();

      expect(choice, const LevelChoice(level: 3, part: 2));
    });

    testWidgets('it offers the last level the program has, and no more', (
      tester,
    ) async {
      LevelChoice? choice;
      await SpiritualNotebookTestApp.pump(
        tester,
        Builder(
          builder: (context) => FilledButton(
            onPressed: () async {
              choice = await ServantLevelDialog.show(
                context,
                levels: const ProgramLevelsDef(
                  count: 4,
                  partsPerLevel: 2,
                  daysPerPart: 120,
                  names: [],
                ),
                current: const LevelChoice(level: 1, part: 1),
              );
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ServantLevelDialogKeys.levelField));
      await tester.pumpAndSettle();
      expect(
        find.byKey(ServantLevelDialogKeys.levelOptionFor(5)),
        findsNothing,
      );
      await tester.tap(
        find.byKey(ServantLevelDialogKeys.levelOptionFor(4)).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ServantLevelDialogKeys.saveButton));
      await tester.pumpAndSettle();

      expect(choice, const LevelChoice(level: 4, part: 1));
    });
  });
}
