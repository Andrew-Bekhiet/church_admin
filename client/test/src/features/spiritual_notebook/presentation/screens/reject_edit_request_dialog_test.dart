import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_message_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_rejection.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/reject_edit_request_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('RejectEditRequestDialog', () {
    const opener = ValueKey(#opener);

    testWidgets('going back rejects nothing', (tester) async {
      EditRequestRejection? rejection;
      await SpiritualNotebookTestApp.pump(
        tester,
        Builder(
          builder: (context) => FilledButton(
            key: opener,
            onPressed: () async {
              rejection = await RejectEditRequestDialog.show(
                context,
                displayName: 'كيرلس بولس',
              );
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.byKey(opener));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ConfirmationDialogKeys.cancelButton));
      await tester.pumpAndSettle();

      expect(rejection, isNull);
    });

    testWidgets('confirming gives the reason without surrounding spaces', (
      tester,
    ) async {
      EditRequestRejection? rejection;
      await SpiritualNotebookTestApp.pump(
        tester,
        Builder(
          builder: (context) => FilledButton(
            key: opener,
            onPressed: () async {
              rejection = await RejectEditRequestDialog.show(
                context,
                displayName: 'كيرلس بولس',
              );
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.byKey(opener));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(RejectEditRequestDialogKeys.reasonField),
        '  الرقم غير صحيح ',
      );
      await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
      await tester.pumpAndSettle();

      expect(rejection, const EditRequestRejection(reason: 'الرقم غير صحيح'));
    });

    testWidgets('confirming without a reason gives none', (tester) async {
      EditRequestRejection? rejection;
      await SpiritualNotebookTestApp.pump(
        tester,
        Builder(
          builder: (context) => FilledButton(
            key: opener,
            onPressed: () async {
              rejection = await RejectEditRequestDialog.show(
                context,
                displayName: 'كيرلس بولس',
              );
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.byKey(opener));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
      await tester.pumpAndSettle();

      expect(rejection, const EditRequestRejection());
    });

    testWidgets('a reason that is too long keeps the dialog open', (
      tester,
    ) async {
      final rejections = <EditRequestRejection?>[];
      await SpiritualNotebookTestApp.pump(
        tester,
        Builder(
          builder: (context) => FilledButton(
            key: opener,
            onPressed: () async => rejections.add(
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

      // The field counts what is seen, the check counts code units.
      await tester.enterText(
        find.byKey(RejectEditRequestDialogKeys.reasonField),
        '🙏' * ServantMessageFormController.rejectionReasonMaxLength,
      );
      await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
      await tester.pumpAndSettle();

      expect(
        find.byKey(RejectEditRequestDialogKeys.reasonField),
        findsOneWidget,
      );
      expect(rejections, isEmpty);
    });
  });
}
