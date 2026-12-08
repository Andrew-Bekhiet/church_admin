import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  const buttons = [
    ServantNotebookAppBarKeys.ownRuleButton,
    ServantNotebookAppBarKeys.medalsButton,
    ServantNotebookAppBarKeys.accountButton,
  ];

  group('ServantNotebookAppBar', () {
    testWidgets('the rule, medals and account buttons open their pages', (
      tester,
    ) async {
      final opened = <Key>[];
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantNotebookAppBar(
          isBeta: false,
          onOpenOwnRule: () => opened.add(buttons[0]),
          onOpenMedals: () => opened.add(buttons[1]),
          onOpenAccount: () => opened.add(buttons[2]),
        ),
      );

      for (final button in buttons) {
        await tester.tap(find.byKey(button));
      }
      await tester.pump();

      expect(opened, buttons);
    });

    testWidgets('a button without its page is disabled', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantNotebookAppBar(isBeta: false),
      );

      for (final button in buttons) {
        expect(tester.widget<IconButton>(find.byKey(button)).onPressed, isNull);
      }
    });
  });
}
