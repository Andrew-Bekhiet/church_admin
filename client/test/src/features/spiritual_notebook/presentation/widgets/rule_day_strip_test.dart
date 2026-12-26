import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('RuleDayStrip', () {
    testWidgets('a day picks that day, «الكل» picks the week', (tester) async {
      final picked = <int?>[];
      await SpiritualNotebookTestApp.pump(
        tester,
        RuleDayStrip(selected: 3, onSelected: picked.add),
      );

      await tester.tap(find.byKey(RuleDayStripKeys.dayFor(0)));
      await tester.tap(find.byKey(RuleDayStripKeys.all));

      expect(picked, [0, null]);
    });

    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';

      testWidgets('the picked day and the others read ($theme)', (
        tester,
      ) async {
        final appTheme = NotebookContrast.appTheme(dark: dark);
        await SpiritualNotebookTestApp.pump(
          tester,
          RuleDayStrip(selected: 0, onSelected: (_) {}),
          theme: appTheme,
        );
        await tester.pumpAndSettle();

        for (final key in [
          RuleDayStripKeys.dayFor(0),
          RuleDayStripKeys.dayFor(1),
        ]) {
          final label = find
              .descendant(of: find.byKey(key), matching: find.byType(RichText))
              .last;
          final chip = tester.widget<Ink>(
            find.ancestor(of: label, matching: find.byType(Ink)).first,
          );
          final fill =
              (chip.decoration as ShapeDecoration?)?.color ??
              Colors.transparent;

          expect(
            NotebookContrast.textColorOf(tester, label).contrastAgainst(
              Color.alphaBlend(fill, appTheme.scaffoldBackgroundColor),
            ),
            greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          );
        }
      });
    }
  });
}
