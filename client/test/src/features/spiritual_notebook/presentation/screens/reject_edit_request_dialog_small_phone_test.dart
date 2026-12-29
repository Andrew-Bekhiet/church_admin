import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_rejection.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/reject_edit_request_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  testWidgets('on a small phone with large text and the keyboard open, the '
      'edit rejection is confirmed with nothing cut', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1
      ..viewInsets = const FakeViewPadding(bottom: 260);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const opener = ValueKey(#opener);
    final answers = <EditRequestRejection?>[];
    await SpiritualNotebookTestApp.pump(
      tester,
      Builder(
        builder: (context) => FilledButton(
          key: opener,
          onPressed: () async => answers.add(
            await RejectEditRequestDialog.show(
              context,
              displayName: 'كيرلس بولس',
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.byKey(opener));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(
      find.byKey(ConfirmationDialogKeys.confirmButton),
    );
    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pumpAndSettle();

    expect(answers, [const EditRequestRejection()]);
  });
}
