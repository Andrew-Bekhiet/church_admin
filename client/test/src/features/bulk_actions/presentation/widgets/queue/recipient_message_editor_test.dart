import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/recipient_message_editor.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../material_ui_test_app.dart';
import '../../../../../shown_texts.dart';

void main() {
  const phone = PhoneContact(id: 'c1', phone: '01000000001');
  final mina = Person(id: 'p1', name: 'مينا عادل', contacts: const [phone]);

  Future<void> pumpEditor(
    WidgetTester tester, {
    required Recipient recipient,
    bool isLocked = false,
    bool showsHint = false,
  }) => tester.pumpWidget(
    MaterialUiTestApp.withThemeAndLocale(
      child: RecipientMessageEditor(
        recipient: recipient,
        isLocked: isLocked,
        showsHint: showsHint,
        onChanged: (_) {},
        onCancelNextChatCountdown: () {},
      ),
    ),
  );

  testWidgets('tapping the message opens it for editing', (tester) async {
    await pumpEditor(
      tester,
      recipient: Recipient.of(mina).copyWith(message: 'كل سنة وانت طيب'),
    );

    await tester.tap(find.byKey(RecipientMessageEditorKeys.bubbleFor(mina)));
    await tester.pumpAndSettle();

    expect(
      find.byKey(RecipientMessageEditorKeys.fieldFor(mina)),
      findsOneWidget,
    );
  });

  testWidgets('tapping elsewhere shows that person’s customized message', (
    tester,
  ) async {
    const elsewhereKey = ValueKey(#elsewhere);
    Recipient recipient = Recipient.of(mina)
        .copyWith(message: 'كل سنة وانت طيب');
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: StatefulBuilder(
          builder: (context, setState) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RecipientMessageEditor(
                recipient: recipient,
                isLocked: false,
                showsHint: true,
                onChanged: (message) => setState(
                  () => recipient = recipient.withCustomizedMessage(message),
                ),
                onCancelNextChatCountdown: () {},
              ),
              const Expanded(child: Material(key: elsewhereKey)),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(RecipientMessageEditorKeys.bubbleFor(mina)));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(RecipientMessageEditorKeys.fieldFor(mina)),
      'مساء الخير',
    );
    await tester.tap(find.byKey(elsewhereKey));
    await tester.pumpAndSettle();

    expect(
      tester.textIn(find.byKey(RecipientMessageEditorKeys.bubbleFor(mina))),
      'مساء الخير',
    );
    expect(
      tester.widget<Text>(find.byKey(RecipientMessageEditorKeys.hint)).data,
      contains(recipient.firstName),
    );
  });

  testWidgets('a locked message does not open for editing', (tester) async {
    await pumpEditor(
      tester,
      recipient: Recipient.of(mina).copyWith(message: 'كل سنة وانت طيب'),
      isLocked: true,
    );

    await tester.tap(find.byKey(RecipientMessageEditorKeys.bubbleFor(mina)));
    await tester.pumpAndSettle();

    expect(find.byKey(RecipientMessageEditorKeys.fieldFor(mina)), findsNothing);
  });

  for (final isCustomized in [false, true]) {
    testWidgets(
      'the hint names the person only when their message is customized '
      '(${isCustomized ? 'customized' : 'not customized'})',
      (tester) async {
        final uncustomized = Recipient.of(mina)
            .copyWith(message: 'كل سنة وانت طيب');
        final recipient = isCustomized
            ? uncustomized.withCustomizedMessage('مساء الخير')
            : uncustomized;

        await pumpEditor(tester, recipient: recipient, showsHint: true);

        expect(
          tester.widget<Text>(find.byKey(RecipientMessageEditorKeys.hint)).data,
          isCustomized
              ? contains(recipient.firstName)
              : isNot(contains(recipient.firstName)),
        );
      },
    );
  }
}
