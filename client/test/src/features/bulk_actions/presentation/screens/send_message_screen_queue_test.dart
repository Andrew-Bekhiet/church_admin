import 'dart:async';

import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_compose_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_summary_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/current_recipient_card.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/message_queue_bottom_bar.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/next_chat_countdown_strip.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/recipient_message_editor.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/recipient_phone_sheet.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/recipient_phone_tile.dart';
import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/application/phone_number_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'send_message_screen_harness.dart';

void main() {
  const minaPhone = PhoneContact(id: 'c1', phone: '01000000001');
  const minaOtherPhone = PhoneContact(id: 'c3', phone: '01000000003');
  const markPhone = PhoneContact(id: 'c2', phone: '01000000002');
  final mina = Person(id: 'p1', name: 'مينا');
  final mark = Person(id: 'p2', name: 'مارك');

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

  Future<void> openChat(WidgetTester tester) async {
    await tester.tap(find.byKey(MessageQueueBottomBarKeys.openChatButton));
    await tester.pumpAndSettle();
  }

  Future<void> openChatAndReturn(WidgetTester tester) async {
    await openChat(tester);
    harness
      ..leaveApp(tester)
      ..returnToApp(tester);
    await tester.pump();
  }

  String? currentName(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(CurrentRecipientCardKeys.name)).data;

  int secondsLeft(WidgetTester tester) => tester
      .widget<NextChatCountdownStrip>(
        find.byKey(MessageQueueBottomBarKeys.countdown),
      )
      .secondsLeft;

  void stubWhatsappLaunch(Future<bool> Function() launch) => when(
    () => harness.launcher.launchWhatsappChat(any(), text: any(named: 'text')),
  ).thenAnswer((_) => launch());

  void verifyChatNeverOpenedWith(PhoneContact contact) => verifyNever(
    () => harness.launcher.launchWhatsappChat(
      PhoneNumberService.I.formatInternational(contact.phone),
      text: any(named: 'text'),
    ),
  );

  testWidgets('returning from a chat asks about the same person', (
    tester,
  ) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];
    await harness.open(tester, persons: {mina, mark});
    await start(tester);

    await openChatAndReturn(tester);

    expect(currentName(tester), mina.name);
    expect(
      find.byKey(MessageQueueBottomBarKeys.sentQuestion),
      findsOneWidget,
    );
  });

  testWidgets('the queue offers no back button, only stopping', (
    tester,
  ) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
    ];
    await harness.open(tester, persons: {mina});
    await start(tester);

    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('going back from the queue stops the pass', (tester) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];
    await harness.open(tester, persons: {mina, mark});
    await start(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(MessageSummaryViewKeys.remainingTitle), findsOneWidget);
  });

  testWidgets('answering sent shows the next person', (tester) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];
    await harness.open(tester, persons: {mina, mark});
    await start(tester);
    await openChatAndReturn(tester);

    await tester.tap(find.byKey(MessageQueueBottomBarKeys.confirmSentButton));
    await tester.pumpAndSettle();

    expect(currentName(tester), mark.name);
  });

  testWidgets('answering not sent shows the next person', (tester) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];
    await harness.open(tester, persons: {mina, mark});
    await start(tester);
    await openChatAndReturn(tester);

    await tester.tap(find.byKey(MessageQueueBottomBarKeys.markNotSentButton));
    await tester.pumpAndSettle();

    expect(currentName(tester), mark.name);
  });

  final countdownStoppers = <String, Key>{
    'answering sent': MessageQueueBottomBarKeys.confirmSentButton,
    'answering not sent': MessageQueueBottomBarKeys.markNotSentButton,
    'cancelling': NextChatCountdownStripKeys.cancelButton,
  };

  for (final MapEntry(key: stopper, value: buttonKey)
      in countdownStoppers.entries) {
    testWidgets('$stopper stops the countdown', (tester) async {
      harness.personsDAO.personsWithPhoneContacts = [
        mina.copyWith(contacts: [minaPhone]),
        mark.copyWith(contacts: [markPhone]),
      ];
      await harness.open(tester, persons: {mina, mark});
      await start(tester, opensNextChat: true);
      await openChatAndReturn(tester);

      await tester.tap(find.byKey(buttonKey));
      await tester.pump(MessageRunCubit.nextChatDelay);

      verifyChatNeverOpenedWith(markPhone);
    });
  }

  testWidgets('the countdown counts the seconds down to the next chat', (
    tester,
  ) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];
    await harness.open(tester, persons: {mina, mark});
    await start(tester, opensNextChat: true);

    await openChatAndReturn(tester);
    final atStart = secondsLeft(tester);
    await tester.pump(
      MessageRunCubit.nextChatDelay - const Duration(seconds: 2),
    );
    final twoSecondsLeft = secondsLeft(tester);
    await tester.pump(const Duration(seconds: 1));
    final oneSecondLeft = secondsLeft(tester);

    expect(
      [atStart, twoSecondsLeft, oneSecondLeft],
      [MessageRunCubit.nextChatDelay.inSeconds, 2, 1],
    );
  });

  testWidgets('leaving the app during the countdown keeps the next chat '
      'closed', (tester) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];
    await harness.open(tester, persons: {mina, mark});
    await start(tester, opensNextChat: true);
    await openChatAndReturn(tester);

    harness.leaveApp(tester);
    await tester.pump(MessageRunCubit.nextChatDelay);

    verifyChatNeverOpenedWith(markPhone);
  });

  testWidgets('a customized message is the one that opens in the chat', (
    tester,
  ) async {
    const customizedMessage = 'مساء الخير يا مينا';
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];
    await harness.open(tester, persons: {mina, mark});
    await start(tester);

    await tester.tap(find.byKey(RecipientMessageEditorKeys.bubbleFor(mina)));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(RecipientMessageEditorKeys.fieldFor(mina)),
      customizedMessage,
    );
    await openChat(tester);

    verify(
      () => harness.launcher.launchWhatsappChat(
        PhoneNumberService.I.formatInternational(minaPhone.phone),
        text: customizedMessage,
      ),
    );
  });

  testWidgets('the chat can still be opened while the keyboard is up', (
    tester,
  ) async {
    const keyboardHeight = 300.0;
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
    ];
    await harness.open(tester, persons: {mina});
    await start(tester);

    await tester.tap(find.byKey(RecipientMessageEditorKeys.bubbleFor(mina)));
    tester.view.viewInsets = FakeViewPadding(
      bottom: keyboardHeight * tester.view.devicePixelRatio,
    );
    await tester.pumpAndSettle();

    final screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(
      tester
          .getRect(find.byKey(MessageQueueBottomBarKeys.openChatButton))
          .bottom,
      lessThanOrEqualTo(screenHeight - keyboardHeight),
    );
  });

  testWidgets('the message of an opened chat cannot be edited', (
    tester,
  ) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];
    await harness.open(tester, persons: {mina, mark});
    await start(tester);
    await openChat(tester);

    await tester.tap(find.byKey(RecipientMessageEditorKeys.bubbleFor(mina)));
    await tester.pumpAndSettle();

    expect(
      find.byKey(RecipientMessageEditorKeys.fieldFor(mina)),
      findsNothing,
    );
  });

  testWidgets('the number picked from the sheet is the one the chat opens on', (
    tester,
  ) async {
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone, minaOtherPhone]),
      mark.copyWith(contacts: [markPhone]),
    ];
    await harness.open(tester, persons: {mina, mark});
    await start(tester);

    await tester.tap(find.byKey(RecipientPhoneTileKeys.pickerFor(mina)));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(RecipientPhoneSheetKeys.optionFor(minaOtherPhone)),
    );
    await tester.pumpAndSettle();
    await openChat(tester);

    verify(
      () => harness.launcher.launchWhatsappChat(
        PhoneNumberService.I.formatInternational(minaOtherPhone.phone),
        text: any(named: 'text'),
      ),
    );
  });

  testWidgets('a number picked on a sheet left open for the previous person '
      "keeps the next person's number", (tester) async {
    const familyPhone = PhoneContact(id: 'c9', phone: '01000000009');
    const sharedFamilyPhone = FamilyPhoneContact(
      contact: familyPhone,
      role: PersonType(id: 'father', name: 'الاب'),
    );
    harness.personsDAO.personsWithPhoneContacts = [
      mina.copyWith(contacts: [minaPhone], familyContacts: [sharedFamilyPhone]),
      mark.copyWith(contacts: [markPhone], familyContacts: [sharedFamilyPhone]),
    ];
    await harness.open(tester, persons: {mina, mark});
    await start(tester, opensNextChat: true);
    final minaLaunch = Completer<bool>();
    stubWhatsappLaunch(() => minaLaunch.future);
    await tester.tap(find.byKey(MessageQueueBottomBarKeys.openChatButton));
    await tester.pump();
    await tester.tap(find.byKey(RecipientPhoneTileKeys.pickerFor(mina)));
    await tester.pumpAndSettle();
    minaLaunch.complete(true);
    await tester.pump();
    stubWhatsappLaunch(() => Completer<bool>().future);
    harness
      ..leaveApp(tester)
      ..returnToApp(tester);
    await tester.pump();
    await tester.pump(MessageRunCubit.nextChatDelay);
    await tester.pump();

    await tester.tap(
      find.byKey(RecipientPhoneSheetKeys.optionFor(familyPhone)),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(RecipientPhoneTileKeys.phoneFor(mark)))
          .data,
      markPhone.phone,
    );
  });
}
