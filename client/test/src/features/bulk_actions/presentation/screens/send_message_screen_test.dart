import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/person_message_fields.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_compose_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_summary_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/send_message_screen.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/message_queue_bottom_bar.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/summary/message_summary_group.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/application/phone_number_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/message_templates/domain/models/message_template.dart';
import 'package:church_admin/src/features/message_templates/presentation/widgets/message_template_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'send_message_screen_harness.dart';

void main() {
  const markPhone = PhoneContact(id: 'c2', phone: '01000000002');
  const minaPhone = PhoneContact(id: 'c1', phone: '01000000001');
  const johnPhone = PhoneContact(id: 'c4', phone: '01000000004');
  final mark = Person(id: 'p2', name: 'مارك');
  final mina = Person(id: 'p1', name: 'مينا');
  final peterWithoutPhone = Person(id: 'p3', name: 'بيتر');
  final john = Person(id: 'p4', name: 'يوحنا');
  final firstNameToken = MessageTemplate.tokenOf(
    PersonMessageFields.firstName,
  );

  late SendMessageScreenHarness harness;

  setUp(() => harness = SendMessageScreenHarness()..install());

  Future<void> pumpScreen(
    WidgetTester tester, {
    required Set<Person> persons,
  }) => harness.open(tester, persons: persons);

  Future<void> startAndOpenFirstChat(WidgetTester tester) async {
    await tester.ensureVisible(
      find.byKey(MessageComposeViewKeys.startButton),
    );
    await tester.tap(find.byKey(MessageComposeViewKeys.startButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MessageQueueBottomBarKeys.openChatButton));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'the preview fills the template for the first selected person with a phone',
    (tester) async {
      harness.personsDAO.personsWithPhoneContacts = [
        peterWithoutPhone,
        mina.copyWith(contacts: [minaPhone]),
        mark.copyWith(contacts: [markPhone]),
      ];
      await pumpScreen(tester, persons: {peterWithoutPhone, mina, mark});

      expect(
        tester.widget<Text>(find.byKey(MessageComposeViewKeys.preview)).data,
        SendMessageScreen.defaultTemplate.renderFor(mina),
      );
    },
  );

  testWidgets('the screen opens with the last message that was sent', (
    tester,
  ) async {
    final lastText = 'اهلا $firstNameToken';
    await harness.userPreferences.setLastWhatsappMessageText(lastText);
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];

    await pumpScreen(tester, persons: {mina, mark});

    expect(
      tester.widget<Text>(find.byKey(MessageComposeViewKeys.preview)).data,
      MessageTemplate(
        text: lastText,
        fields: SendMessageScreen.defaultTemplate.fields,
      ).renderFor(mina),
    );
  });

  test('the message greets a person by their first name only', () {
    const firstName = 'مينا';
    const familyName = 'عادل';
    final message = SendMessageScreen.defaultTemplate.renderFor(
      Person(id: 'p4', name: ' $firstName $familyName '),
    );

    expect(message, contains(firstName));
    expect(message, isNot(contains(familyName)));
  });

  testWidgets('the preview follows edits to the template', (tester) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];
    await pumpScreen(tester, persons: {mina, mark});

    await tester.enterText(
      find.byKey(MessageTemplateFieldKeys.textField),
      'اهلا $firstNameToken',
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(MessageComposeViewKeys.preview)).data,
      'اهلا ${mina.name}',
    );
  });

  testWidgets("the customized message is sent to the first person's phone", (
    tester,
  ) async {
    final customizedText = 'اهلا $firstNameToken';
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];
    await pumpScreen(tester, persons: {mina, mark});
    await tester.enterText(
      find.byKey(MessageTemplateFieldKeys.textField),
      customizedText,
    );
    await tester.pumpAndSettle();

    await startAndOpenFirstChat(tester);

    verify(
      () => harness.launcher.launchWhatsappChat(
        PhoneNumberService.I.formatInternational(minaPhone.phone),
        text: MessageTemplate(
          text: customizedText,
          fields: SendMessageScreen.defaultTemplate.fields,
        ).renderFor(mina),
      ),
    ).called(1);
  });

  testWidgets('an opened chat cannot be skipped', (tester) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
      peterWithoutPhone,
    ];
    await pumpScreen(tester, persons: {mina, mark, peterWithoutPhone});
    await startAndOpenFirstChat(tester);

    expect(find.byKey(MessageQueueBottomBarKeys.skipButton), findsNothing);
  });

  Future<void> turnOnOpeningTheNextChat(WidgetTester tester) async {
    await tester.ensureVisible(
      find.byKey(MessageComposeViewKeys.opensNextChatOnReturnSwitch),
    );
    await tester.tap(
      find.byKey(MessageComposeViewKeys.opensNextChatOnReturnSwitch),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('returning to the app after a chat counts down to the next one', (
    tester,
  ) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];
    await pumpScreen(tester, persons: {mina, mark});
    await turnOnOpeningTheNextChat(tester);
    await startAndOpenFirstChat(tester);

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(find.byKey(MessageQueueBottomBarKeys.countdown), findsOneWidget);
  });

  testWidgets('a dialog over the app does not count as returning from a chat', (
    tester,
  ) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];
    await pumpScreen(tester, persons: {mina, mark});
    await turnOnOpeningTheNextChat(tester);
    await startAndOpenFirstChat(tester);

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(find.byKey(MessageQueueBottomBarKeys.countdown), findsNothing);
  });

  testWidgets('an empty message cannot be started', (tester) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
      peterWithoutPhone,
    ];
    await pumpScreen(tester, persons: {mina, mark, peterWithoutPhone});

    await tester.enterText(find.byKey(MessageTemplateFieldKeys.textField), ' ');
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<ButtonStyleButton>(
            find.byKey(MessageComposeViewKeys.startButton),
          )
          .onPressed,
      isNull,
    );
  });

  Future<void> openFirstChatThenSkipTheNext(WidgetTester tester) async {
    await startAndOpenFirstChat(tester);
    await tester.tap(find.byKey(MessageQueueBottomBarKeys.confirmSentButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MessageQueueBottomBarKeys.skipButton));
    await tester.pumpAndSettle();
  }

  testWidgets('the summary counts the sent and skipped people', (
    tester,
  ) async {
    const sentCount = 2;
    const skippedCount = 1;
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
      john.copyWith(contacts: [johnPhone]),
    ];
    await pumpScreen(tester, persons: {mina, mark, john});

    await startAndOpenFirstChat(tester);
    await tester.tap(find.byKey(MessageQueueBottomBarKeys.confirmSentButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MessageQueueBottomBarKeys.openChatButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MessageQueueBottomBarKeys.confirmSentButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MessageQueueBottomBarKeys.skipButton));
    await tester.pumpAndSettle();

    expect(
      [
        MessageSummaryViewKeys.sentTitle,
        MessageSummaryViewKeys.skippedTitle,
      ].map(
        (titleKey) => tester
            .widget<Text>(
              find.byKey(MessageSummaryGroupKeys.countFor(titleKey)),
            )
            .data,
      ),
      [sentCount.inArabicDigits, skippedCount.inArabicDigits],
    );
  });

  testWidgets('the summary lists the people who have no phone', (
    tester,
  ) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
      peterWithoutPhone,
    ];
    await pumpScreen(tester, persons: {mina, mark, peterWithoutPhone});

    await openFirstChatThenSkipTheNext(tester);

    expect(
      find.byKey(
        MessageSummaryViewKeys.withoutPhoneFor(peterWithoutPhone),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    "adding a number in the summary opens that person's page",
    (tester) async {
      harness.personsDAO.personsWithPhoneContacts = [
        mina.copyWith(contacts: [minaPhone]),
        mark.copyWith(contacts: [markPhone]),
        peterWithoutPhone,
      ];
      await pumpScreen(tester, persons: {mina, mark, peterWithoutPhone});
      await openFirstChatThenSkipTheNext(tester);

      await tester.tap(
        find.byKey(MessageSummaryViewKeys.addPhoneFor(peterWithoutPhone)),
      );
      await tester.pumpAndSettle();

      expect(
        find
            .byKey(
              SendMessageScreenHarnessKeys.personPageFor(peterWithoutPhone.id),
            )
            .hitTestable(),
        findsOneWidget,
      );
    },
  );

  testWidgets('a number added from the summary puts that person back in the '
      'run', (tester) async {
    const peterPhone = PhoneContact(id: 'c3', phone: '01000000003');
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
      peterWithoutPhone,
    ];
    await pumpScreen(tester, persons: {mina, mark, peterWithoutPhone});
    await openFirstChatThenSkipTheNext(tester);
    final resumeButton = find.byKey(MessageSummaryViewKeys.resumeButton);
    final resumesOfferedBeforeAdding = resumeButton.evaluate().length;
    await tester.tap(
      find.byKey(MessageSummaryViewKeys.addPhoneFor(peterWithoutPhone)),
    );
    await tester.pumpAndSettle();
    harness.personsDAO.personsWithPhoneContacts = [
      peterWithoutPhone.copyWith(contacts: [peterPhone]),
    ];

    Navigator.of(
      tester.element(
        find.byKey(
          SendMessageScreenHarnessKeys.personPageFor(peterWithoutPhone.id),
        ),
      ),
    ).pop();
    await tester.pumpAndSettle();

    expect(
      [
        resumesOfferedBeforeAdding,
        find
            .byKey(MessageSummaryViewKeys.withoutPhoneFor(peterWithoutPhone))
            .evaluate()
            .length,
        resumeButton.evaluate().length,
      ],
      [0, 0, 1],
    );
  });
}
