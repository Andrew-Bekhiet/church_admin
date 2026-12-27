import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_compose_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_queue_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/message_queue_bottom_bar.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/open_failed_notice.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'send_message_screen_harness.dart';

void main() {
  late SendMessageScreenHarness harness;

  setUp(() => harness = SendMessageScreenHarness()..install());

  final othersInWords = <int, String>{
    1: 'وآخر',
    2: 'وآخران',
    3: 'و${3.inArabicDigits} آخرين',
    10: 'و${10.inArabicDigits} آخرين',
    11: 'و${11.inArabicDigits} آخر',
    100: 'و${100.inArabicDigits} آخر',
  };

  for (final MapEntry(key: othersCount, value: expectedOthers)
      in othersInWords.entries) {
    testWidgets(
      'the up-next line agrees in Arabic with an others count of $othersCount',
      (tester) async {
        final persons = [
          for (int index = 0; index < othersCount + 3; index++)
            Person(
              id: 'p$index',
              name: 'شخص ${index.inArabicDigits}',
              contacts: [
                PhoneContact(id: 'c$index', phone: '0100000000$index'),
              ],
            ),
        ];
        final secondUpNext = persons[2];
        harness.personsDAO.personsWithPhoneContacts = persons;

        await harness.open(tester, persons: persons.toSet());
        await tester.ensureVisible(
          find.byKey(MessageComposeViewKeys.startButton),
        );
        await tester.tap(find.byKey(MessageComposeViewKeys.startButton));
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<Text>(find.byKey(MessageQueueViewKeys.upNext))
              .textSpan
              ?.toPlainText(),
          endsWith('${secondUpNext.name} $expectedOthers'),
        );
      },
    );
  }

  testWidgets('the notice that a chat could not open shows only after it '
      'failed to open', (tester) async {
    when(
      () =>
          harness.launcher.launchWhatsappChat(any(), text: any(named: 'text')),
    ).thenAnswer((_) async => false);
    final mina = Person(
      id: 'p1',
      name: 'مينا',
      contacts: const [PhoneContact(id: 'c1', phone: '01000000001')],
    );
    harness.personsDAO.personsWithPhoneContacts = [mina];
    await harness.open(tester, persons: {mina});
    await tester.ensureVisible(find.byKey(MessageComposeViewKeys.startButton));
    await tester.tap(find.byKey(MessageComposeViewKeys.startButton));
    await tester.pumpAndSettle();
    final noticesBeforeOpening = find
        .byKey(OpenFailedNoticeKeys.self)
        .evaluate()
        .length;

    await tester.tap(find.byKey(MessageQueueBottomBarKeys.openChatButton));
    await tester.pumpAndSettle();

    expect(
      [
        noticesBeforeOpening,
        find.byKey(OpenFailedNoticeKeys.self).evaluate().length,
      ],
      [0, 1],
    );
  });
}
