import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'send_message_screen_harness.dart';

void main() {
  const minaPhone = PhoneContact(id: 'c1', phone: '01000000001');
  final mina = Person(id: 'p1', name: 'مينا');
  const smsLabels = SmsChannelLabels();
  const whatsappWithSmsFallback = SendWhatsappMessageBulkAction(
    platform: CurrentPlatformService(PlatformValue.android),
  );
  const whatsappWithoutUsableFallback = SendWhatsappMessageBulkAction(
    platform: CurrentPlatformService(PlatformValue.web),
  );

  late SendMessageScreenHarness harness;

  setUp(() => harness = SendMessageScreenHarness()..install());

  Future<void> start(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(MessageComposeViewKeys.startButton));
    await tester.tap(find.byKey(MessageComposeViewKeys.startButton));
    await tester.pumpAndSettle();
  }

  Future<void> tapAndSettle(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  void stubWhatsappLaunch({required bool isLaunched}) => when(
    () => harness.launcher.launchWhatsappChat(any(), text: any(named: 'text')),
  ).thenAnswer((_) async => isLaunched);

  void stubSmsLaunch({required bool isLaunched}) => when(
    () => harness.launcher.launchSMSChat(any(), text: any(named: 'text')),
  ).thenAnswer((_) async => isLaunched);

  testWidgets('a chat WhatsApp could not open offers to send it by SMS', (
    tester,
  ) async {
    stubWhatsappLaunch(isLaunched: false);
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: const [minaPhone]),
    ];
    await harness.open(
      tester,
      persons: {mina},
      action: whatsappWithSmsFallback,
    );
    await start(tester);

    await tapAndSettle(tester, MessageQueueBottomBarKeys.openChatButton);

    expect(
      find.byKey(CurrentRecipientCardKeys.sendInsteadButton),
      findsOneWidget,
    );
  });

  testWidgets('a chat WhatsApp could not open says WhatsApp failed', (
    tester,
  ) async {
    stubWhatsappLaunch(isLaunched: false);
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: const [minaPhone]),
    ];
    await harness.open(
      tester,
      persons: {mina},
      action: whatsappWithSmsFallback,
    );
    await start(tester);

    await tapAndSettle(tester, MessageQueueBottomBarKeys.openChatButton);

    expect(
      find.descendant(
        of: find.byKey(CurrentRecipientCardKeys.failedToOpen),
        matching: find.text(const WhatsappChannelLabels().openFailedTitle),
      ),
      findsOneWidget,
    );
  });

  testWidgets('no SMS is offered where the device cannot send one', (
    tester,
  ) async {
    stubWhatsappLaunch(isLaunched: false);
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: const [minaPhone]),
    ];
    await harness.open(
      tester,
      persons: {mina},
      action: whatsappWithoutUsableFallback,
    );
    await start(tester);

    await tapAndSettle(tester, MessageQueueBottomBarKeys.openChatButton);

    expect(find.byKey(CurrentRecipientCardKeys.failedToOpen), findsOneWidget);
    expect(
      find.byKey(CurrentRecipientCardKeys.sendInsteadButton),
      findsNothing,
    );
  });

  testWidgets(
    'an SMS sent instead that cannot open says the messages app failed',
    (tester) async {
      stubWhatsappLaunch(isLaunched: false);
      stubSmsLaunch(isLaunched: false);
      harness.personsDAO.personsWithPhoneContacts = [
        mina.copyWith(contacts: const [minaPhone]),
      ];
      await harness.open(
        tester,
        persons: {mina},
        action: whatsappWithSmsFallback,
      );
      await start(tester);
      await tapAndSettle(tester, MessageQueueBottomBarKeys.openChatButton);

      await tapAndSettle(tester, CurrentRecipientCardKeys.sendInsteadButton);

      expect(
        find.descendant(
          of: find.byKey(CurrentRecipientCardKeys.failedToOpen),
          matching: find.text(smsLabels.openFailedTitle),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(CurrentRecipientCardKeys.failedToOpen),
          matching: find.textContaining(smsLabels.openFailedReason),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(CurrentRecipientCardKeys.sendInsteadButton),
        findsNothing,
      );
    },
  );

  testWidgets(
    'the summary says the messages app failed for whoever SMS could not reach',
    (tester) async {
      stubWhatsappLaunch(isLaunched: false);
      stubSmsLaunch(isLaunched: false);
      harness.personsDAO.personsWithPhoneContacts = [
        mina.copyWith(contacts: const [minaPhone]),
      ];
      await harness.open(
        tester,
        persons: {mina},
        action: whatsappWithSmsFallback,
      );
      await start(tester);
      await tapAndSettle(tester, MessageQueueBottomBarKeys.openChatButton);
      await tapAndSettle(tester, CurrentRecipientCardKeys.sendInsteadButton);

      await tapAndSettle(tester, MessageQueueViewKeys.stopButton);

      final reason = tester.widget<Text>(
        find.byKey(MessageSummaryViewKeys.openFailedFor(mina)),
      );
      expect(reason.data, smsLabels.openFailedTitle);
    },
  );

  testWidgets('the summary says who was reached by SMS instead', (
    tester,
  ) async {
    stubWhatsappLaunch(isLaunched: false);
    stubSmsLaunch(isLaunched: true);
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: const [minaPhone]),
    ];
    await harness.open(
      tester,
      persons: {mina},
      action: whatsappWithSmsFallback,
    );
    await start(tester);
    await tapAndSettle(tester, MessageQueueBottomBarKeys.openChatButton);
    await tapAndSettle(tester, CurrentRecipientCardKeys.sendInsteadButton);

    await tapAndSettle(tester, MessageQueueBottomBarKeys.confirmSentButton);
    await tapAndSettle(
      tester,
      MessageSummaryGroupKeys.foldToggleFor(MessageSummaryViewKeys.sentTitle),
    );

    final reachedBy = tester.widget<Text>(
      find.byKey(MessageSummaryViewKeys.reachedByFallbackFor(mina)),
    );
    expect(reachedBy.data, smsLabels.reachedByLabel);
  });

  testWidgets(
    'sending SMS from the summary starts a pass over the not sent and not '
    'opened, on SMS',
    (tester) async {
      stubWhatsappLaunch(isLaunched: false);
      harness.personsDAO.personsWithPhoneContacts = [
        mina.copyWith(contacts: const [minaPhone]),
      ];
      await harness.open(
        tester,
        persons: {mina},
        action: whatsappWithSmsFallback,
      );
      await start(tester);
      await tapAndSettle(tester, MessageQueueBottomBarKeys.openChatButton);
      await tapAndSettle(tester, MessageQueueBottomBarKeys.skipButton);

      await tapAndSettle(tester, MessageSummaryViewKeys.retryOnFallbackButton);

      expect(
        find.descendant(
          of: find.byKey(MessageQueueBottomBarKeys.openChatButton),
          matching: find.text(smsLabels.openChatLabel),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('the summary offers no SMS where the device cannot send one', (
    tester,
  ) async {
    stubWhatsappLaunch(isLaunched: false);
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: const [minaPhone]),
    ];
    await harness.open(
      tester,
      persons: {mina},
      action: whatsappWithoutUsableFallback,
    );
    await start(tester);
    await tapAndSettle(tester, MessageQueueBottomBarKeys.openChatButton);
    await tapAndSettle(tester, MessageQueueBottomBarKeys.skipButton);

    expect(
      find.byKey(MessageSummaryViewKeys.notSentOrOpenFailedFor(mina)),
      findsOneWidget,
    );
    expect(
      find.byKey(MessageSummaryViewKeys.retryOnFallbackButton),
      findsNothing,
    );
  });
}
