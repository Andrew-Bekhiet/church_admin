import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  final startLabelsByCount = <int, String>{
    1: 'ابدأ مع مخدوم واحد',
    2: 'ابدأ مع مخدومَين',
    3: 'ابدأ مع ${3.inArabicDigits} مخدومين',
    10: 'ابدأ مع ${10.inArabicDigits} مخدومين',
    11: 'ابدأ مع ${11.inArabicDigits} مخدومًا',
    100: 'ابدأ مع ${100.inArabicDigits} مخدوم',
  };

  for (final MapEntry(key: withPhoneCount, value: expectedLabel)
      in startLabelsByCount.entries) {
    testWidgets(
      'the start button phrases a count of $withPhoneCount in Arabic',
      (tester) async {
        final persons = [
          for (int index = 0; index < withPhoneCount; index++)
            Person(
              id: 'p$index',
              name: 'مخدوم ${index.inArabicDigits}',
              contacts: [PhoneContact(id: 'c$index', phone: '0100000$index')],
            ),
        ];
        harness.personsDAO.personsWithPhoneContacts = persons;

        await harness.open(tester, persons: persons.toSet());

        expect(
          tester
              .widget<Text>(
                find.descendant(
                  of: find.byKey(MessageComposeViewKeys.startButton),
                  matching: find.byType(Text),
                ),
              )
              .data,
          expectedLabel,
        );
      },
    );
  }

  testWidgets('the start button phrases nobody with a phone in the plural', (
    tester,
  ) async {
    harness.personsDAO.personsWithPhoneContacts = [mina];

    await harness.open(tester, persons: {mina});

    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(MessageComposeViewKeys.startButton),
              matching: find.byType(Text),
            ),
          )
          .data,
      'ابدأ مع ${0.inArabicDigits} مخدومين',
    );
  });

  const findThemInTheSummary = 'بدون رقم هاتف — ستجدهم في الملخص لتضيف أرقامهم';
  final withoutPhoneNotesByCount = <int, String>{
    1: 'مخدوم واحد بدون رقم هاتف — ستجده في الملخص لتضيف رقمه',
    2: 'مخدومان بدون رقم هاتف — ستجدهما في الملخص لتضيف رقميهما',
    3: '${3.inArabicDigits} مخدومين $findThemInTheSummary',
    10: '${10.inArabicDigits} مخدومين $findThemInTheSummary',
    11: '${11.inArabicDigits} مخدومًا $findThemInTheSummary',
    100: '${100.inArabicDigits} مخدوم $findThemInTheSummary',
  };

  for (final MapEntry(key: withoutPhoneCount, value: expectedNote)
      in withoutPhoneNotesByCount.entries) {
    testWidgets(
      'the note about people without a phone agrees with a count of '
      '$withoutPhoneCount',
      (tester) async {
        final withoutPhone = [
          for (int index = 0; index < withoutPhoneCount; index++)
            Person(
              id: 'withoutPhone$index',
              name: 'مخدوم ${index.inArabicDigits}',
            ),
        ];
        harness.personsDAO.personsWithPhoneContacts = [
          mina.copyWith(contacts: [minaPhone]),
          ...withoutPhone,
        ];

        await harness.open(tester, persons: {mina, ...withoutPhone});

        expect(
          tester
              .widget<Text>(find.byKey(MessageComposeViewKeys.withoutPhoneNote))
              .data,
          expectedNote,
        );
      },
    );
  }

  for (final withoutPhoneCount in [1, 2, 3, 11, 100]) {
    testWidgets(
      'with nobody of $withoutPhoneCount selected having a phone, the note '
      'does not send the servant to the unreachable summary',
      (tester) async {
        final withoutPhone = [
          for (int index = 0; index < withoutPhoneCount; index++)
            Person(
              id: 'withoutPhone$index',
              name: 'مخدوم ${index.inArabicDigits}',
            ),
        ];
        harness.personsDAO.personsWithPhoneContacts = withoutPhone;

        await harness.open(tester, persons: withoutPhone.toSet());

        expect(
          tester
              .widget<Text>(find.byKey(MessageComposeViewKeys.withoutPhoneNote))
              .data,
          isNot(contains('الملخص')),
        );
      },
    );
  }

  testWidgets('the run can still be started while the keyboard is up', (
    tester,
  ) async {
    const keyboardHeight = 300.0;
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
    ];
    await harness.open(tester, persons: {mina});

    await tester.tap(find.byKey(MessageTemplateFieldKeys.textField));
    tester.view.viewInsets = FakeViewPadding(
      bottom: keyboardHeight * tester.view.devicePixelRatio,
    );
    await tester.pumpAndSettle();

    final screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(
      tester.getRect(find.byKey(MessageComposeViewKeys.startButton)).bottom,
      lessThanOrEqualTo(screenHeight - keyboardHeight),
    );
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
