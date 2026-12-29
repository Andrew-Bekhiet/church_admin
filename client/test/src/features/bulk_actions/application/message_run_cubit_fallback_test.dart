import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/bulk_actions/application/current_chat_state.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'message_run_cubit_fixture.dart';

void main() {
  final mina = MessageRunCubitFixture.mina;
  final mark = MessageRunCubitFixture.mark;
  const minaPhone = MessageRunCubitFixture.minaPhone;
  const minaOtherPhone = MessageRunCubitFixture.minaOtherPhone;
  const markPhone = MessageRunCubitFixture.markPhone;

  late MessageRunCubitFixture fixture;

  setUp(() => fixture = MessageRunCubitFixture());

  bool canUseFallbackChannelAfterLoading(MessageRunCubit cubit) =>
      (cubit.state as MessageRunComposing).canUseFallbackChannel;

  group('loading', () {
    blocTest<MessageRunCubit, MessageRunState>(
      'a run with an SMS fallback the device can use offers it',
      build: () => fixture.buildCubit(
        persons: {mina},
        fallbackChannel: fixture.androidSmsChannel,
      ),
      act: (cubit) => cubit.load(),
      verify: (cubit) =>
          expect(canUseFallbackChannelAfterLoading(cubit), isTrue),
    );

    blocTest<MessageRunCubit, MessageRunState>(
      'a run on an iPhone that cannot send texts offers no SMS fallback',
      setUp: () => when(
        () => fixture.smsComposer.canSendSms(),
      ).thenAnswer((_) async => false),
      build: () => fixture.buildCubit(
        persons: {mina},
        fallbackChannel: fixture.iosSmsChannel,
      ),
      act: (cubit) => cubit.load(),
      verify: (cubit) =>
          expect(canUseFallbackChannelAfterLoading(cubit), isFalse),
    );

    blocTest<MessageRunCubit, MessageRunState>(
      'a failed check for the SMS fallback offers none and still loads the run',
      setUp: () => when(
        () => fixture.smsComposer.canSendSms(),
      ).thenThrow(PlatformException(code: 'channel-error')),
      build: () => fixture.buildCubit(
        persons: {mina},
        fallbackChannel: fixture.iosSmsChannel,
      ),
      act: (cubit) => cubit.load(),
      verify: (cubit) =>
          expect(canUseFallbackChannelAfterLoading(cubit), isFalse),
    );

    blocTest<MessageRunCubit, MessageRunState>(
      'a run without a fallback channel offers none',
      build: () => fixture.buildCubit(persons: {mina}),
      act: (cubit) => cubit.load(),
      verify: (cubit) =>
          expect(canUseFallbackChannelAfterLoading(cubit), isFalse),
    );
  });

  group('sending by SMS instead', () {
    blocTest<MessageRunCubit, MessageRunState>(
      'opens the messages app on the same number with the same message',
      setUp: () {
        fixture
          ..stubWhatsappLaunch(() async => false)
          ..stubSmsLaunch(isLaunched: true);
      },
      build: () =>
          fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
      seed: () => fixture.sendingTemplateTo(
        recipients: [
          fixture.recipientOf(mark, [markPhone]),
        ],
        canUseFallbackChannel: true,
      ),
      act: (cubit) async {
        await cubit.openCurrentChat();
        await cubit.moveCurrentToFallbackAndOpenChat();
      },
      verify: (_) => verify(
        () => fixture.launcher.launchSMSChat(
          MessageRunCubitFixture.phoneNumbers.formatInternational(
            markPhone.phone,
          ),
          text: fixture.template.renderFor(mark),
        ),
      ),
    );

    blocTest<MessageRunCubit, MessageRunState>(
      'leaves the send to the servant to confirm once the messages app opens',
      setUp: () {
        fixture
          ..stubWhatsappLaunch(() async => false)
          ..stubSmsLaunch(isLaunched: true);
      },
      build: () =>
          fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
      seed: () => fixture.sendingTemplateTo(
        recipients: [
          fixture.recipientOf(mark, [markPhone]),
        ],
        canUseFallbackChannel: true,
      ),
      act: (cubit) async {
        await cubit.openCurrentChat();
        await cubit.moveCurrentToFallbackAndOpenChat();
      },
      verify: (cubit) {
        final state = MessageRunCubitFixture.sendingStateOf(cubit);
        expect(state.chatState, CurrentChatState.open);
      },
    );

    blocTest<MessageRunCubit, MessageRunState>(
      'a person sent by SMS stays marked as reached by SMS',
      setUp: () {
        fixture
          ..stubWhatsappLaunch(() async => false)
          ..stubSmsLaunch(isLaunched: true);
      },
      build: () =>
          fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
      seed: () => fixture.sendingTemplateTo(
        recipients: [
          fixture.recipientOf(mark, [markPhone]),
          fixture.recipientOf(mina, [minaPhone]),
        ],
        canUseFallbackChannel: true,
      ),
      act: (cubit) async {
        await cubit.openCurrentChat();
        await cubit.moveCurrentToFallbackAndOpenChat();
        cubit.confirmSentAndShowNext();
      },
      verify: (cubit) {
        final markAfterSend = MessageRunCubitFixture.sendingStateOf(
          cubit,
        ).recipients.first;
        expect(markAfterSend.status, RecipientStatus.sent);
        expect(markAfterSend.usesFallbackChannel, isTrue);
      },
    );

    blocTest<MessageRunCubit, MessageRunState>(
      'retrying a person moved to SMS tries SMS again',
      setUp: () {
        fixture
          ..stubWhatsappLaunch(() async => false)
          ..stubSmsLaunch(isLaunched: false);
      },
      build: () =>
          fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
      seed: () => fixture.sendingTemplateTo(
        recipients: [
          fixture.recipientOf(mark, [markPhone]),
        ],
        canUseFallbackChannel: true,
      ),
      act: (cubit) async {
        await cubit.openCurrentChat();
        await cubit.moveCurrentToFallbackAndOpenChat();
        fixture.stubSmsLaunch(isLaunched: true);
        await cubit.openCurrentChat();
      },
      verify: (cubit) => expect(
        MessageRunCubitFixture.sendingStateOf(cubit).chatState,
        CurrentChatState.open,
      ),
    );

    blocTest<MessageRunCubit, MessageRunState>(
      'picking another number after moving to SMS goes back to WhatsApp',
      setUp: () {
        fixture
          ..stubWhatsappLaunch(() async => false)
          ..stubSmsLaunch(isLaunched: false);
      },
      build: () =>
          fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
      seed: () => fixture.sendingTemplateTo(
        recipients: [
          fixture.recipientOf(mina, [minaPhone, minaOtherPhone]),
        ],
        canUseFallbackChannel: true,
      ),
      act: (cubit) async {
        await cubit.openCurrentChat();
        await cubit.moveCurrentToFallbackAndOpenChat();
        cubit.selectPhone(minaOtherPhone);
        await cubit.openCurrentChat();
      },
      verify: (_) => verify(
        () => fixture.launcher.launchWhatsappChat(
          MessageRunCubitFixture.phoneNumbers.formatInternational(
            minaOtherPhone.phone,
          ),
          text: fixture.template.renderFor(mina),
        ),
      ),
    );

    blocTest<MessageRunCubit, MessageRunState>(
      'an SMS that opens after the number was changed back is still counted '
      'as SMS',
      build: () =>
          fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
      seed: () => fixture.sendingTemplateTo(
        recipients: [
          fixture.recipientOf(mina, [minaPhone, minaOtherPhone]),
        ],
        canUseFallbackChannel: true,
      ),
      act: (cubit) async {
        fixture.stubWhatsappLaunch(() async => false);
        await cubit.openCurrentChat();
        final smsLaunch = Completer<bool>();
        when(
          () => fixture.launcher.launchSMSChat(any(), text: any(named: 'text')),
        ).thenAnswer((_) => smsLaunch.future);
        final openingSms = cubit.moveCurrentToFallbackAndOpenChat();

        cubit
          ..selectPhone(minaOtherPhone)
          ..selectPhone(minaPhone);
        smsLaunch.complete(true);
        await openingSms;
      },
      verify: (cubit) => expect(
        MessageRunCubitFixture.sendingStateOf(
          cubit,
        ).current.usesFallbackChannel,
        isTrue,
      ),
    );

    blocTest<MessageRunCubit, MessageRunState>(
      'is ignored when the run offers no fallback',
      setUp: () => fixture.stubWhatsappLaunch(() async => false),
      build: () =>
          fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
      seed: () => fixture.sendingTemplateTo(
        recipients: [
          fixture.recipientOf(mark, [markPhone]),
        ],
      ),
      act: (cubit) async {
        await cubit.openCurrentChat();
        await cubit.moveCurrentToFallbackAndOpenChat();
      },
      verify: (_) => verifyNever(
        () => fixture.launcher.launchSMSChat(any(), text: any(named: 'text')),
      ),
    );

    blocTest<MessageRunCubit, MessageRunState>(
      'is ignored for a person already moved to SMS',
      setUp: () {
        fixture
          ..stubWhatsappLaunch(() async => false)
          ..stubSmsLaunch(isLaunched: false);
      },
      build: () =>
          fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
      seed: () => fixture.sendingTemplateTo(
        recipients: [
          fixture.recipientOf(mark, [markPhone]),
        ],
        canUseFallbackChannel: true,
      ),
      act: (cubit) async {
        await cubit.openCurrentChat();
        await cubit.moveCurrentToFallbackAndOpenChat();
        fixture.stubSmsLaunch(isLaunched: true);
        await cubit.moveCurrentToFallbackAndOpenChat();
      },
      verify: (cubit) => expect(
        MessageRunCubitFixture.sendingStateOf(cubit).chatState,
        CurrentChatState.failedToOpen,
      ),
    );

    blocTest<MessageRunCubit, MessageRunState>(
      'is ignored while a WhatsApp retry is still opening',
      build: () =>
          fixture.buildCubit(fallbackChannel: fixture.androidSmsChannel),
      seed: () => fixture.sendingTemplateTo(
        recipients: [
          fixture.recipientOf(mark, [markPhone]),
        ],
        canUseFallbackChannel: true,
      ),
      act: (cubit) async {
        fixture.stubWhatsappLaunch(() async => false);
        await cubit.openCurrentChat();
        fixture.holdWhatsappLaunches();
        unawaited(cubit.openCurrentChat());

        await cubit.moveCurrentToFallbackAndOpenChat();
      },
      verify: (cubit) => expect(
        MessageRunCubitFixture.sendingStateOf(
          cubit,
        ).current.usesFallbackChannel,
        isFalse,
      ),
    );
  });
}
