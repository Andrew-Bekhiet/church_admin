import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const displayName = 'كيرلس بولس';
  const openDialogKey = ValueKey('open_reject_edit_dialog');

  group('RejectEditRequestDialog', () {
    testWidgets(
      'displays title with displayName and optional reason field and returns null on cancel',
      (tester) async {
        String? dialogResult = 'sentinel';

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  key: openDialogKey,
                  onPressed: () async {
                    dialogResult = await RejectEditRequestDialog.show(
                      context,
                      displayName: displayName,
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byKey(openDialogKey));
        await tester.pumpAndSettle();

        expect(find.text('ترفض تعديل $displayName؟'), findsOneWidget);
        expect(
          find.byKey(ServantRequestsScreenKeys.rejectEditReasonField),
          findsOneWidget,
        );

        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextButton),
          ),
        );
        await tester.pumpAndSettle();

        expect(dialogResult, isNull);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'returns trimmed reason on confirm without controller disposal error after dialog settles',
      (tester) async {
        String? dialogResult;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  key: openDialogKey,
                  onPressed: () async {
                    dialogResult = await RejectEditRequestDialog.show(
                      context,
                      displayName: displayName,
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.byKey(openDialogKey));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(ServantRequestsScreenKeys.rejectEditReasonField),
          '  الرقم غير صحيح  ',
        );
        await tester.pump();

        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(FilledButton),
          ),
        );
        await tester.pumpAndSettle();

        expect(dialogResult, 'الرقم غير صحيح');
        expect(tester.takeException(), isNull);
      },
    );
  });
}
