import 'dart:async';

import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_and_part.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_levels_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_level_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  group('ServantLevelDialog', () {
    testWidgets('saving untouched keeps his current level and part', (
      tester,
    ) async {
      LevelAndPart? choice;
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
                current: const LevelAndPart(level: 3, part: 2),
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

      expect(choice, const LevelAndPart(level: 3, part: 2));
    });

    testWidgets('it offers the last level the program has, and no more', (
      tester,
    ) async {
      LevelAndPart? choice;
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
                current: const LevelAndPart(level: 1, part: 1),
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

      expect(choice, const LevelAndPart(level: 4, part: 1));
    });

    testWidgets('a second activation of «حفظ» leaves the page under it', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        Builder(
          builder: (context) => FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => Scaffold(
                  body: FilledButton(
                    key: const ValueKey(#under),
                    onPressed: () => unawaited(
                      ServantLevelDialog.show(
                        context,
                        current: const LevelAndPart(level: 1, part: 1),
                      ),
                    ),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
            child: const Text('page'),
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      await tester.tapKey(const ValueKey(#under));
      final save = tester
          .widget<ButtonStyleButton>(
            find.byKey(ServantLevelDialogKeys.saveButton),
          )
          .onPressed;

      save?.call();
      save?.call();
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey(#under)), findsOneWidget);
    });
  });
}
