import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../material_ui_test_app.dart';

void main() {
  const minaPhone = PhoneContact(id: 'c1', phone: '01000000001');
  const minaOtherPhone = PhoneContact(id: 'c2', phone: '01000000002');
  final mina = Person(
    id: 'p1',
    name: 'مينا',
    contacts: const [minaPhone, minaOtherPhone],
  );

  testWidgets('a number picked from the sheet becomes the shown number', (
    tester,
  ) async {
    Recipient recipient = Recipient.of(mina);
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: StatefulBuilder(
          builder: (context, setState) => RecipientPhoneTile(
            recipient: recipient,
            phase: CurrentRecipientPhase.ready,
            onSelectPhone: (phone) => setState(
              () => recipient = recipient.copyWith(selectedPhone: phone),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(RecipientPhoneTileKeys.pickerFor(mina)));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(RecipientPhoneSheetKeys.optionFor(minaOtherPhone)),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(RecipientPhoneTileKeys.phoneFor(mina)))
          .data,
      minaOtherPhone.phone,
    );
  });

  testWidgets('the number of an opened chat cannot be changed', (tester) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: RecipientPhoneTile(
          recipient: Recipient.of(mina),
          phase: CurrentRecipientPhase.chatOpen,
          onSelectPhone: (_) {},
        ),
      ),
    );

    expect(find.byKey(RecipientPhoneTileKeys.pickerFor(mina)), findsNothing);
  });
}
