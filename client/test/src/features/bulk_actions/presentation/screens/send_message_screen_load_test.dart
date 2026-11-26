import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

import 'send_message_screen_harness.dart';

void main() {
  const minaPhone = PhoneContact(id: 'c1', phone: '01000000001');
  final mina = Person(id: 'p1', name: 'مينا');

  late SendMessageScreenHarness harness;

  setUp(() => harness = SendMessageScreenHarness()..install());

  testWidgets('retrying after a failed load goes on to composing', (
    tester,
  ) async {
    harness.personsDAO
      ..personsWithPhoneContacts = [
        mina.copyWith(contacts: [minaPhone]),
      ]
      ..phoneContactsError = Exception('offline');
    await harness.open(tester, persons: {mina});
    harness.personsDAO.phoneContactsError = null;

    await tester.tap(find.byKey(MessageRunLoadFailureViewKeys.retryButton));
    await tester.pumpAndSettle();

    expect(find.byKey(MessageComposeViewKeys.startButton), findsOneWidget);
  });

  testWidgets('cancelling a failed load closes the screen', (tester) async {
    harness.personsDAO.phoneContactsError = Exception('offline');
    await harness.open(tester, persons: {mina});

    await tester.tap(find.byKey(MessageRunAppBarKeys.cancelButton));
    await tester.pumpAndSettle();

    expect(
      find.byKey(SendMessageScreenHarnessKeys.runAction).hitTestable(),
      findsOneWidget,
    );
  });
}
