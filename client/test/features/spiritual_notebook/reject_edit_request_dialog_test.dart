import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/pump_spiritual_notebook.dart';

void main() {
  group('RejectEditRequestDialog', () {
    testWidgets('going back rejects nothing', (tester) async {
      EditRequestRejection? rejection;
      await pumpSpiritualNotebookApp(
        tester,
        Builder(
          builder: (context) => FilledButton(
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
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(RejectEditRequestDialogKeys.cancelButton));
      await tester.pumpAndSettle();

      expect(rejection, isNull);
    });

    testWidgets('confirming gives the reason without surrounding spaces', (
      tester,
    ) async {
      EditRequestRejection? rejection;
      await pumpSpiritualNotebookApp(
        tester,
        Builder(
          builder: (context) => FilledButton(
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
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(RejectEditRequestDialogKeys.reasonField),
        '  الرقم غير صحيح ',
      );
      await tester.tap(find.byKey(RejectEditRequestDialogKeys.confirmButton));
      await tester.pumpAndSettle();

      expect(rejection, const EditRequestRejection(reason: 'الرقم غير صحيح'));
    });

    testWidgets('confirming without a reason gives none', (tester) async {
      EditRequestRejection? rejection;
      await pumpSpiritualNotebookApp(
        tester,
        Builder(
          builder: (context) => FilledButton(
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
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(RejectEditRequestDialogKeys.confirmButton));
      await tester.pumpAndSettle();

      expect(rejection, const EditRequestRejection());
    });
  });
}
