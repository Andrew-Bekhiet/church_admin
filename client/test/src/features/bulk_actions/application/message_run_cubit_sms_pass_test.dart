import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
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
    'the SMS pass goes through those not sent and those whose app could not '
    'open, on SMS',
    build: () => fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
    seed: () => passEndedWith([
      recipientWith(mark, markPhone, RecipientStatus.openFailed),
      recipientWith(peter, peterPhone, RecipientStatus.sent),
      recipientWith(mina, minaPhone, RecipientStatus.notSent),
    ], canUseFallbackChannel: true),
    act: (cubit) => cubit.resumeWithNotSentOrOpenFailedOnFallback(),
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
    'people left from a stopped pass ride along in the SMS pass on their own '
    'channel',
    build: () => fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
    seed: () => passEndedWith([
      recipientWith(mark, markPhone, RecipientStatus.notSent),
      recipientWith(peter, peterPhone, RecipientStatus.pending),
    ], canUseFallbackChannel: true),
    act: (cubit) => cubit.resumeWithNotSentOrOpenFailedOnFallback(),
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).passRecipients.map(
        (recipient) => (recipient.person.id, recipient.usesFallbackChannel),
      ),
      [(mark.id, true), (peter.id, false)],
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'the SMS pass after the first pass shows as a resumed pass',
    setUp: () => fixture.stubWhatsappLaunch(() async => false),
    build: () => fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
    seed: () => MessageRunComposing(
      recipients: [
        fixture.recipientOf(mina, [minaPhone]),
      ],
      opensNextChatOnReturn: false,
      canUseFallbackChannel: true,
    ),
    act: (cubit) async {
      cubit.saveTextAndStart(fixture.template);
      await cubit.openCurrentChat();
      cubit
        ..skipCurrent()
        ..resumeWithNotSentOrOpenFailedOnFallback();
    },
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).isResumedPass,
      isTrue,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'the SMS pass leaves out the skipped',
    build: () => fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
    seed: () => passEndedWith([
      recipientWith(peter, peterPhone, RecipientStatus.skipped),
      recipientWith(mina, minaPhone, RecipientStatus.notSent),
    ], canUseFallbackChannel: true),
    act: (cubit) => cubit.resumeWithNotSentOrOpenFailedOnFallback(),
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
      cubit.resumeWithNotSentOrOpenFailedOnFallback();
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
        ..resumeWithNotSentOrOpenFailedOnFallback()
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
    'the SMS pass is ignored when the run offers no fallback',
    build: () => fixture.buildCubit(),
    seed: () => passEndedWith([
      recipientWith(mina, minaPhone, RecipientStatus.notSent),
    ], canUseFallbackChannel: false),
    act: (cubit) => cubit.resumeWithNotSentOrOpenFailedOnFallback(),
    expect: () => <MessageRunState>[],
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'the SMS pass is ignored when nobody is not sent or failed to open',
    build: () => fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
    seed: () => passEndedWith([
      recipientWith(mark, markPhone, RecipientStatus.pending),
      recipientWith(mina, minaPhone, RecipientStatus.sent),
    ], canUseFallbackChannel: true),
    act: (cubit) => cubit.resumeWithNotSentOrOpenFailedOnFallback(),
    expect: () => <MessageRunState>[],
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a finished run counts its SMS passes',
    setUp: () => fixture.stubSmsLaunch(isLaunched: false),
    build: () => fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
    seed: () => passEndedWith([
      recipientWith(mark, markPhone, RecipientStatus.pending),
      recipientWith(mina, minaPhone, RecipientStatus.notSent),
    ], canUseFallbackChannel: true),
    act: (cubit) async {
      cubit
        ..resume()
        ..skipCurrent()
        ..resumeWithNotSentOrOpenFailedOnFallback();
      await cubit.openCurrentChat();
      cubit
        ..skipCurrent()
        ..resumeWithNotSentOrOpenFailedOnFallback();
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
