import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('RuleSaveBar', () {
    testWidgets('a tap saves once', (tester) async {
      int saves = 0;
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleSaveBar(
          label: 'حفظ القانون',
          isSaving: false,
          onSave: () => saves++,
        ),
      );

      await tester.tap(find.byKey(RuleSaveBarKeys.save));

      expect(saves, 1);
    });

    testWidgets('while it saves, a second tap does nothing', (tester) async {
      int saves = 0;
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleSaveBar(
          label: 'حفظ القانون',
          isSaving: true,
          onSave: () => saves++,
        ),
      );

      await tester.tap(find.byKey(RuleSaveBarKeys.save));

      expect(saves, 0);
      expect(find.byKey(RuleSaveBarKeys.progress), findsOneWidget);
    });

    testWidgets('who the change reaches is read above the button', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleSaveBar(
          label: 'حفظ القانون',
          isSaving: false,
          note: 'هيوصل للفصل كله',
          onSave: () {},
        ),
      );

      expect(
        tester.getRect(find.byKey(RuleSaveBarKeys.note)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(RuleSaveBarKeys.save)).top),
      );
    });

    testWidgets('a failure is read above the button', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleSaveBar(
          label: 'حفظ القانون',
          isSaving: false,
          error: 'مفيش إنترنت',
          onSave: () {},
        ),
      );

      expect(
        tester.getRect(find.byKey(RuleSaveBarKeys.error)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(RuleSaveBarKeys.save)).top),
      );
    });

    testWidgets('a failure is announced when it appears', (tester) async {
      final semantics = tester.ensureSemantics();

      await SpiritualNotebookTestApp.pump(
        tester,
        RuleSaveBar(
          label: 'حفظ القانون',
          isSaving: false,
          error: 'مفيش إنترنت',
          onSave: () {},
        ),
      );

      expect(
        tester.getSemantics(find.byKey(RuleSaveBarKeys.error)),
        isSemantics(isLiveRegion: true),
      );
      semantics.dispose();
    });

    for (final dark in [false, true]) {
      for (final isSaving in [false, true]) {
        final when =
            '${dark ? 'dark' : 'light'}, ${isSaving ? 'saving' : 'idle'}';

        testWidgets('the failure, the note and the button read ($when)', (
          tester,
        ) async {
          await SpiritualNotebookTestApp.pump(
            tester,
            RuleSaveBar(
              label: 'حفظ القانون',
              isSaving: isSaving,
              note: 'هيوصل للفصل كله',
              error: 'مفيش إنترنت',
              onSave: () {},
            ),
            theme: NotebookContrast.appTheme(dark: dark),
          );
          await tester.pump(const Duration(seconds: 1));

          for (final line in [
            find.byKey(RuleSaveBarKeys.error),
            find.byKey(RuleSaveBarKeys.note),
            find.descendant(
              of: find.byKey(RuleSaveBarKeys.save),
              matching: find.byType(Text),
            ),
          ]) {
            expect(
              NotebookContrast.textColorOf(
                tester,
                line,
              ).contrastAgainst(NotebookContrast.surfaceUnder(tester, line)),
              greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
            );
          }
        });
      }
    }
  });
}
