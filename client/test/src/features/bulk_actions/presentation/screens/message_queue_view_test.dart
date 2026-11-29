import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
}
