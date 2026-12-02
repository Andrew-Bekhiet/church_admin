import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/pump_spiritual_notebook.dart';

void main() {
  const displayName = 'كيرلس بولس';

  group('RejectEditRequestDialog', () {
    testWidgets(
      'displays title with displayName and optional reason field and returns null on cancel',
      (tester) async {
        String? dialogResult = 'sentinel';

        await pumpSpiritualNotebookApp(
          tester,
          Builder(
            builder: (context) => FilledButton(
              onPressed: () async {
                dialogResult = await RejectEditRequestDialog.show(
                  context,
                  displayName: displayName,
                );
              },
              child: const Text('open'),
            ),
          ),
        );

        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();

        final titleFinder = find.byKey(RejectEditRequestDialogKeys.title);
        expect(titleFinder, findsOneWidget);
        expect(
          tester.widget<Text>(titleFinder).data,
          'ترفض تعديل $displayName؟',
        );
        expect(
          find.byKey(ServantRequestsScreenKeys.rejectEditReasonField),
          findsOneWidget,
        );
        expect(
          find.byKey(RejectEditRequestDialogKeys.cancelButton),
          findsOneWidget,
        );
        expect(
          find.byKey(RejectEditRequestDialogKeys.confirmButton),
          findsOneWidget,
        );

        await tester.tap(find.byKey(RejectEditRequestDialogKeys.cancelButton));
        await tester.pumpAndSettle();

        expect(dialogResult, isNull);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'returns trimmed reason on confirm without controller disposal error after dialog settles',
      (tester) async {
        String? dialogResult;

        await pumpSpiritualNotebookApp(
          tester,
          Builder(
            builder: (context) => FilledButton(
              onPressed: () async {
                dialogResult = await RejectEditRequestDialog.show(
                  context,
                  displayName: displayName,
                );
              },
              child: const Text('open'),
            ),
          ),
        );

        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(ServantRequestsScreenKeys.rejectEditReasonField),
          '  الرقم غير صحيح  ',
        );
        await tester.pump();

        await tester.tap(find.byKey(RejectEditRequestDialogKeys.confirmButton));
        await tester.pumpAndSettle();

        expect(dialogResult, 'الرقم غير صحيح');
        expect(tester.takeException(), isNull);
      },
    );
  });
}
