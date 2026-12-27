import 'package:church_admin/src/features/bulk_actions/application/current_chat_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/recipient_phone_sheet.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/recipient_phone_tile.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../material_ui_test_app.dart';

void main() {
  for (final chatState in [
    CurrentChatState.unopened,
    CurrentChatState.failedToOpen,
  ]) {
    testWidgets(
      'a number picked from the sheet becomes the shown number (${chatState.name})',
      (tester) async {
        const minaPhone = PhoneContact(id: 'c1', phone: '01000000001');
        const minaOtherPhone = PhoneContact(id: 'c2', phone: '01000000002');
        final mina = Person(
          id: 'p1',
          name: 'مينا',
          contacts: const [minaPhone, minaOtherPhone],
        );
        Recipient recipient = Recipient.of(mina);
        await tester.pumpWidget(
          MaterialUiTestApp.withThemeAndLocale(
            child: StatefulBuilder(
              builder: (context, setState) => RecipientPhoneTile(
                recipient: recipient,
                chatState: chatState,
                onSelectPhone: (phone) => setState(
                  () => recipient = recipient.copyWith(selectedPhone: phone),
                ),
                onCancelNextChatCountdown: () {},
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
      },
    );
  }

  testWidgets('the number of an opened chat cannot be changed', (tester) async {
    const minaPhone = PhoneContact(id: 'c1', phone: '01000000001');
    const minaOtherPhone = PhoneContact(id: 'c2', phone: '01000000002');
    final mina = Person(
      id: 'p1',
      name: 'مينا',
      contacts: const [minaPhone, minaOtherPhone],
    );
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: RecipientPhoneTile(
          recipient: Recipient.of(mina),
          chatState: CurrentChatState.open,
          onSelectPhone: (_) {},
          onCancelNextChatCountdown: () {},
        ),
      ),
    );

    await tester.tap(find.byKey(RecipientPhoneTileKeys.phoneFor(mina)));
    await tester.pumpAndSettle();

    expect(
      find.byKey(RecipientPhoneSheetKeys.optionFor(minaOtherPhone)),
      findsNothing,
    );
  });
}
