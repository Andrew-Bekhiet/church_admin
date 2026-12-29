import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_choice_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  for (final dark in [false, true]) {
    for (final isSelected in [false, true]) {
      testWidgets(
        'a chip that is ${isSelected ? 'picked' : 'not picked'} reads '
        '(${dark ? 'dark' : 'light'})',
        (tester) async {
          const chip = ValueKey(#chip);
          await SpiritualNotebookTestApp.pump(
            tester,
            Center(
              child: NotebookChoiceChip(
                key: chip,
                label: 'أحد',
                isSelected: isSelected,
                onSelected: (_) {},
              ),
            ),
            theme: NotebookContrast.appTheme(dark: dark),
          );
          await tester.pumpAndSettle();

          final (:label, :fill) = NotebookContrast.chipColorsOf(
            tester,
            find.byKey(chip),
          );
          expect(
            label.contrastAgainst(fill),
            greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          );
        },
      );
    }
  }
}
