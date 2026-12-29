import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/custom_item_form.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('CustomItemForm', () {
    for (final dark in [false, true]) {
      testWidgets('the add button reads (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        await SpiritualNotebookTestApp.pump(
          tester,
          CustomItemForm(onSubmit: (_) {}),
          theme: NotebookContrast.appTheme(dark: dark),
        );

        final label = find.descendant(
          of: find.byKey(CustomItemFormKeys.submit),
          matching: find.byType(Text),
        );
        expect(
          NotebookContrast.textColorOf(
            tester,
            label,
          ).contrastAgainst(NotebookContrast.surfaceUnder(tester, label)),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
        );
      });
    }
  });
}
