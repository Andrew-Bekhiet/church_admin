import 'package:church_admin/src/core/models/platform_value.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/services/sms_composer_api.g.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/message_channel_labels.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_compose_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_queue_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_summary_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_sms_message_bulk_action.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/current_recipient_card.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/message_queue_bottom_bar.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/open_failed_notice.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/recipient_message_editor.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/recipient_phone_tile.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../shown_texts.dart';
import 'send_message_screen_harness.dart';

void main() {
  const minaPhone = PhoneContact(id: 'c1', phone: '01000000001');
  const markPhone = PhoneContact(id: 'c2', phone: '01000000002');
  const markOtherPhone = PhoneContact(id: 'c3', phone: '01000000003');
  final mina = Person(id: 'p1', name: 'مينا');
  final mark = Person(id: 'p2', name: 'مارك');

  late SendMessageScreenHarness harness;
  late SendSmsMessageBulkAction androidSms;
  late SendSmsMessageBulkAction iosSms;

  setUp(() {
    harness = SendMessageScreenHarness()..install();
    androidSms = harness.smsActionOn(
      const CurrentPlatformService(PlatformValue.android),
    );
    iosSms = harness.smsActionOn(
      const CurrentPlatformService(PlatformValue.ios),
    );
  });

  Future<void> start(WidgetTester tester, {bool opensNextChat = false}) async {
    if (opensNextChat) {
      await tester.ensureVisible(
        find.byKey(MessageComposeViewKeys.opensNextChatOnReturnSwitch),
      );
      await tester.tap(
        find.byKey(MessageComposeViewKeys.opensNextChatOnReturnSwitch),
      );
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.byKey(MessageComposeViewKeys.startButton));
    await tester.tap(find.byKey(MessageComposeViewKeys.startButton));
    await tester.pumpAndSettle();
  }

  Future<void> openMessage(WidgetTester tester) async {
    await tester.tap(find.byKey(MessageQueueBottomBarKeys.openChatButton));
    await tester.pump();
  }

  void stubSmsLaunch({required bool isLaunched}) => when(
    () => harness.launcher.launchSMSChat(any(), text: any(named: 'text')),
  ).thenAnswer((_) async => isLaunched);

  void stubIosSheetResult(SmsComposeResult result) => when(
    () => harness.smsComposer.composeSms(any(), any()),
  ).thenAnswer((_) async => result);

  String? currentName(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(CurrentRecipientCardKeys.name)).data;

  testWidgets('an SMS run offers to open the message rather than a chat', (
    tester,
  ) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: const [minaPhone]),
    ];
    await harness.open(tester, persons: {mina}, action: androidSms);
    await start(tester);

    expect(
      tester.textIn(find.byKey(MessageQueueBottomBarKeys.openChatButton)),
      const SmsChannelLabels().openChatLabel,
    );
  });

  testWidgets('an SMS that cannot open says the messages app failed to open', (
    tester,
  ) async {
    stubSmsLaunch(isLaunched: false);
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: const [minaPhone]),
    ];
    await harness.open(tester, persons: {mina}, action: androidSms);
    await start(tester);

    await openMessage(tester);

    expect(
      tester.textIn(find.byKey(OpenFailedNoticeKeys.title)),
      const SmsChannelLabels().openFailedTitle,
    );
  });

  testWidgets(
    'the summary says the messages app failed to open for whoever it could '
    'not reach',
    (tester) async {
      stubSmsLaunch(isLaunched: false);
      harness.personsDAO.personsWithPhoneContacts = [
        mina.copyWith(contacts: const [minaPhone]),
      ];
      await harness.open(tester, persons: {mina}, action: androidSms);
      await start(tester);

      await openMessage(tester);
      await tester.tap(find.byKey(MessageQueueViewKeys.stopButton));
      await tester.pumpAndSettle();

      final reason = tester.widget<Text>(
        find.byKey(MessageSummaryViewKeys.openFailedFor(mina)),
      );
      expect(reason.data, const SmsChannelLabels().openFailedTitle);
    },
  );

  testWidgets(
    'after a message sent on iOS the queue counts down to the next person',
    (tester) async {
      stubIosSheetResult(SmsComposeResult.sent);
      harness.personsDAO.personsWithPhoneContacts = [
        mina.copyWith(contacts: const [minaPhone]),
        mark.copyWith(contacts: const [markPhone]),
      ];
      await harness.open(tester, persons: {mina, mark}, action: iosSms);
      await start(tester, opensNextChat: true);

      await openMessage(tester);

      expect(currentName(tester), mark.name);
      expect(find.byKey(MessageQueueBottomBarKeys.countdown), findsOneWidget);
    },
  );

  testWidgets(
    'starting to edit the next message during the countdown stops it',
    (tester) async {
      stubIosSheetResult(SmsComposeResult.sent);
      harness.personsDAO.personsWithPhoneContacts = [
        mina.copyWith(contacts: const [minaPhone]),
        mark.copyWith(contacts: const [markPhone]),
      ];
      await harness.open(tester, persons: {mina, mark}, action: iosSms);
      await start(tester, opensNextChat: true);
      await openMessage(tester);

      await tester.tap(find.byKey(RecipientMessageEditorKeys.bubbleFor(mark)));
      await tester.pump();

      expect(find.byKey(MessageQueueBottomBarKeys.countdown), findsNothing);
    },
  );

  testWidgets(
    'starting to pick another number during the countdown stops it',
    (tester) async {
      stubIosSheetResult(SmsComposeResult.sent);
      harness.personsDAO.personsWithPhoneContacts = [
        mina.copyWith(contacts: const [minaPhone]),
        mark.copyWith(contacts: const [markPhone, markOtherPhone]),
      ];
      await harness.open(tester, persons: {mina, mark}, action: iosSms);
      await start(tester, opensNextChat: true);
      await openMessage(tester);

      await tester.tap(find.byKey(RecipientPhoneTileKeys.pickerFor(mark)));
      await tester.pump();

      expect(find.byKey(MessageQueueBottomBarKeys.countdown), findsNothing);
    },
  );
}
