import 'package:church_admin/src/core/models/platform_value.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/message_channel_labels.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_compose_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_queue_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_summary_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_whatsapp_message_bulk_action.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/message_queue_bottom_bar.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/open_failed_notice.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/summary/message_summary_group.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../shown_texts.dart';
import 'send_message_screen_harness.dart';

void main() {
  const minaPhone = PhoneContact(id: 'c1', phone: '01000000001');
  final mina = Person(id: 'p1', name: 'مينا');
  const smsLabels = SmsChannelLabels();

  late SendMessageScreenHarness harness;
  late SendWhatsappMessageBulkAction whatsappWithSmsFallback;
  late SendWhatsappMessageBulkAction whatsappWithoutUsableFallback;

  setUp(() {
    harness = SendMessageScreenHarness()..install();
    whatsappWithSmsFallback = harness.whatsappActionOn(
      const CurrentPlatformService(PlatformValue.android),
    );
    whatsappWithoutUsableFallback = harness.whatsappActionOn(
      const CurrentPlatformService(PlatformValue.web),
    );
  });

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
      find.byKey(OpenFailedNoticeKeys.sendInsteadButton),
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
      tester.textIn(find.byKey(OpenFailedNoticeKeys.title)),
      const WhatsappChannelLabels().openFailedTitle,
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

    expect(find.byKey(OpenFailedNoticeKeys.self), findsOneWidget);
    expect(
      find.byKey(OpenFailedNoticeKeys.sendInsteadButton),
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

      await tapAndSettle(tester, OpenFailedNoticeKeys.sendInsteadButton);

      expect(
        tester.textIn(find.byKey(OpenFailedNoticeKeys.title)),
        smsLabels.openFailedTitle,
      );
      expect(
        tester.textIn(find.byKey(OpenFailedNoticeKeys.reason)),
        contains(smsLabels.openFailedReason),
      );
      expect(
        find.byKey(OpenFailedNoticeKeys.sendInsteadButton),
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
      await tapAndSettle(tester, OpenFailedNoticeKeys.sendInsteadButton);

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
    await tapAndSettle(tester, OpenFailedNoticeKeys.sendInsteadButton);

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
        tester.textIn(find.byKey(MessageQueueBottomBarKeys.openChatButton)),
        smsLabels.openChatLabel,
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
