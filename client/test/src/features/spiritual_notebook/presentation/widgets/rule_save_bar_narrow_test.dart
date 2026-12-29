import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  testWidgets('on a narrow phone with large text the save button says its '
      'whole label', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await SpiritualNotebookTestApp.pump(
      tester,
      RuleSaveBar(
        label: 'حفظ القانون الروحي',
        isSaving: false,
        onSave: () {},
      ),
    );

    expect(
      tester
          .renderObject<RenderParagraph>(
            find.descendant(
              of: find.byKey(RuleSaveBarKeys.save),
              matching: find.byType(RichText),
            ),
          )
          .didExceedMaxLines,
      isFalse,
    );
  });
}
