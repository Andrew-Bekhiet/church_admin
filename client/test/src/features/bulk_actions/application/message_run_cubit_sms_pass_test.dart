import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'message_run_cubit_fixture.dart';

void main() {
  final mina = MessageRunCubitFixture.mina;
  final mark = MessageRunCubitFixture.mark;
  final peter = MessageRunCubitFixture.peter;
  const minaPhone = MessageRunCubitFixture.minaPhone;
  const markPhone = MessageRunCubitFixture.markPhone;
  const peterPhone = MessageRunCubitFixture.peterPhone;

  late MessageRunCubitFixture fixture;

  setUp(() {
    fixture = MessageRunCubitFixture()..stubSmsLaunch(isLaunched: true);
  });

  Recipient recipientWith(
    Person person,
    PhoneContact phone,
    RecipientStatus status,
  ) => fixture
      .recipientOf(person, [phone])
      .withMessageFrom(fixture.template)
      .copyWith(status: status);

  MessageRunPassEnded passEndedWith(
    List<Recipient> recipients, {
    required bool canUseFallbackChannel,
  }) => MessageRunPassEnded(
    recipients: recipients,
    opensNextChatOnReturn: false,
    canUseFallbackChannel: canUseFallbackChannel,
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'sending SMS to the unreached goes through those not sent and those '
    'whose app could not open, on SMS',
    build: () => fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
    seed: () => passEndedWith([
      recipientWith(mark, markPhone, RecipientStatus.openFailed),
      recipientWith(peter, peterPhone, RecipientStatus.sent),
      recipientWith(mina, minaPhone, RecipientStatus.notSent),
    ], canUseFallbackChannel: true),
    act: (cubit) => cubit.retryNotSentOrOpenFailedOnFallback(),
    verify: (cubit) {
      final passRecipients = MessageRunCubitFixture.sendingStateOf(
        cubit,
      ).passRecipients;
      expect(
        passRecipients.map((recipient) => recipient.person.id),
        [mark.id, mina.id],
      );
      expect(
        passRecipients.every((recipient) => recipient.usesFallbackChannel),
        isTrue,
      );
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'the SMS pass leaves out the skipped',
    build: () => fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
    seed: () => passEndedWith([
      recipientWith(peter, peterPhone, RecipientStatus.skipped),
      recipientWith(mina, minaPhone, RecipientStatus.notSent),
    ], canUseFallbackChannel: true),
    act: (cubit) => cubit.retryNotSentOrOpenFailedOnFallback(),
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(
        cubit,
      ).passRecipients.map((recipient) => recipient.person.id),
      [mina.id],
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'opening a message in the SMS pass opens the messages app',
    build: () => fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
    seed: () => passEndedWith([
      recipientWith(mina, minaPhone, RecipientStatus.notSent),
    ], canUseFallbackChannel: true),
    act: (cubit) async {
      cubit.retryNotSentOrOpenFailedOnFallback();
      await cubit.openCurrentChat();
    },
    verify: (_) => verify(
      () => fixture.launcher.launchSMSChat(
        MessageRunCubitFixture.phoneNumbers.formatInternational(
          minaPhone.phone,
        ),
        text: fixture.template.renderFor(mina),
      ),
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'resuming a stopped SMS pass keeps the rest on SMS',
    build: () => fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
    seed: () => passEndedWith([
      recipientWith(mark, markPhone, RecipientStatus.openFailed),
      recipientWith(mina, minaPhone, RecipientStatus.notSent),
    ], canUseFallbackChannel: true),
    act: (cubit) {
      cubit
        ..retryNotSentOrOpenFailedOnFallback()
        ..skipCurrent()
        ..stop()
        ..resume();
    },
    verify: (cubit) {
      final current = MessageRunCubitFixture.sendingStateOf(cubit).current;
      expect(current.person.id, mina.id);
      expect(current.usesFallbackChannel, isTrue);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'sending SMS to the unreached is ignored when the run offers no fallback',
    build: () => fixture.buildCubit(),
    seed: () => passEndedWith([
      recipientWith(mina, minaPhone, RecipientStatus.notSent),
    ], canUseFallbackChannel: false),
    act: (cubit) => cubit.retryNotSentOrOpenFailedOnFallback(),
    expect: () => <MessageRunState>[],
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'sending SMS to the unreached is ignored when nobody is unreached',
    build: () => fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
    seed: () => passEndedWith([
      recipientWith(mina, minaPhone, RecipientStatus.sent),
    ], canUseFallbackChannel: true),
    act: (cubit) => cubit.retryNotSentOrOpenFailedOnFallback(),
    expect: () => <MessageRunState>[],
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a finished run counts its SMS passes',
    setUp: () => fixture.stubSmsLaunch(isLaunched: false),
    build: () => fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
    seed: () => passEndedWith([
      recipientWith(mina, minaPhone, RecipientStatus.notSent),
    ], canUseFallbackChannel: true),
    act: (cubit) async {
      cubit.retryNotSentOrOpenFailedOnFallback();
      await cubit.openCurrentChat();
      cubit
        ..skipCurrent()
        ..retryNotSentOrOpenFailedOnFallback();
    },
    verify: (_) => expect(
      fixture.analytics
          .trackedEventsOf<BulkMessageRunFinish>()
          .single
          .properties['sms_pass_count'],
      2,
    ),
  );
}
