import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

import 'send_message_screen_harness.dart';

void main() {
  const minaPhone = PhoneContact(id: 'c1', phone: '01000000001');
  final mina = Person(id: 'p1', name: 'مينا');

  late SendMessageScreenHarness harness;

  setUp(() => harness = SendMessageScreenHarness()..install());

  testWidgets('a message kept from last time says so', (tester) async {
    await harness.userPreferences.setLastWhatsappMessageText('اهلا');
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
    ];

    await harness.open(tester, persons: {mina});

    expect(find.byKey(MessageComposeViewKeys.lastSentTextNote), findsOneWidget);
  });

  testWidgets('a first message carries no note about last time', (
    tester,
  ) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
    ];

    await harness.open(tester, persons: {mina});

    expect(find.byKey(MessageComposeViewKeys.startButton), findsOneWidget);
    expect(find.byKey(MessageComposeViewKeys.lastSentTextNote), findsNothing);
  });

  testWidgets('cancelling while composing closes the screen', (tester) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
    ];
    await harness.open(tester, persons: {mina});

    await tester.tap(find.byKey(MessageRunAppBarKeys.cancelButton));
    await tester.pumpAndSettle();

    expect(
      find.byKey(SendMessageScreenHarnessKeys.runAction).hitTestable(),
      findsOneWidget,
    );
  });
}
