import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'send_message_screen_harness.dart';

void main() {
  const minaPhone = PhoneContact(id: 'c1', phone: '01000000001');
  const markPhone = PhoneContact(id: 'c2', phone: '01000000002');
  const markOtherPhone = PhoneContact(id: 'c3', phone: '01000000003');
  final mina = Person(id: 'p1', name: 'مينا');
  final mark = Person(id: 'p2', name: 'مارك');
  const androidSms = SendSmsMessageBulkAction(
    platform: CurrentPlatformService(PlatformValue.android),
  );
  const iosSms = SendSmsMessageBulkAction(
    platform: CurrentPlatformService(PlatformValue.ios),
  );

  late SendMessageScreenHarness harness;

  setUp(() => harness = SendMessageScreenHarness()..install());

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
      find.descendant(
        of: find.byKey(MessageQueueBottomBarKeys.openChatButton),
        matching: find.text(const SmsChannelLabels().openChatLabel),
      ),
      findsOneWidget,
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
      find.descendant(
        of: find.byKey(CurrentRecipientCardKeys.failedToOpen),
        matching: find.text(const SmsChannelLabels().openFailedTitle),
      ),
      findsOneWidget,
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
