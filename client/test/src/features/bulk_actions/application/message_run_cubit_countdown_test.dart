import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/bulk_actions/application/current_chat_state.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import 'message_run_cubit_fixture.dart';

void main() {
  final mina = MessageRunCubitFixture.mina;
  final mark = MessageRunCubitFixture.mark;
  final peter = MessageRunCubitFixture.peter;
  const minaPhone = MessageRunCubitFixture.minaPhone;
  const minaOtherPhone = MessageRunCubitFixture.minaOtherPhone;
  const markPhone = MessageRunCubitFixture.markPhone;
  const oneSecond = Duration(seconds: 1);

  late MessageRunCubitFixture fixture;

  setUp(() => fixture = MessageRunCubitFixture());

  void openMarkAndReturn(MessageRunCubit cubit, FakeAsync async) {
    unawaited(cubit.openCurrentChat());
    async.flushMicrotasks();
    cubit.maybeStartNextChatCountdownOnReturn();
    async.flushMicrotasks();
  }

  blocTest<MessageRunCubit, MessageRunState>(
    'returning counts down the seconds before the next chat opens',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => fakeAsync((async) {
      openMarkAndReturn(cubit, async);
      async.elapse(oneSecond);
    }),
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).secondsBeforeNextChat,
      MessageRunCubit.nextChatDelay.inSeconds - 1,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'the next chat does not open before the countdown ends',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => fakeAsync((async) {
      openMarkAndReturn(cubit, async);
      async.elapse(MessageRunCubit.nextChatDelay - oneSecond);
    }),
    verify: (_) => fixture.verifyOnlyChatsOpenedInOrder([(mark, markPhone)]),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'the next chat opens when the countdown ends',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => fakeAsync((async) {
      openMarkAndReturn(cubit, async);
      async.elapse(MessageRunCubit.nextChatDelay);
    }),
    verify: (_) => fixture.verifyOnlyChatsOpenedInOrder([
      (mark, markPhone),
      (mina, minaPhone),
    ]),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'when the countdown ends the person before stays sent and the next one '
    'has their chat open',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => fakeAsync((async) {
      openMarkAndReturn(cubit, async);
      async.elapse(MessageRunCubit.nextChatDelay);
    }),
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.recipients.first.status, RecipientStatus.sent);
      expect(state.current.person.id, mina.id);
      expect(state.chatState, CurrentChatState.open);
      expect(state.secondsBeforeNextChat, isNull);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a next chat that fails to open when the countdown ends stays on that '
    'person with the failure and counts down no further',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => fakeAsync((async) {
      openMarkAndReturn(cubit, async);
      fixture.stubWhatsappLaunch(() async => false);
      async.elapse(MessageRunCubit.nextChatDelay * 2);
    }),
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.current.person.id, mina.id);
      expect(state.chatState, CurrentChatState.failedToOpen);
      expect(state.secondsBeforeNextChat, isNull);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'returning from the last chat of the pass starts no countdown',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(peter, []),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => fakeAsync((async) => openMarkAndReturn(cubit, async)),
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).secondsBeforeNextChat,
      isNull,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'returning without an open chat starts no countdown',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => cubit.maybeStartNextChatCountdownOnReturn(),
    expect: () => <MessageRunState>[],
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'turning on opening the next chat mid-run counts down to it on return',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
    ),
    act: (cubit) => fakeAsync((async) {
      cubit.setOpensNextChatOnReturn(isEnabled: true);
      openMarkAndReturn(cubit, async);
      async.elapse(MessageRunCubit.nextChatDelay);
    }),
    verify: (_) => fixture.verifyOnlyChatsOpenedInOrder([
      (mark, markPhone),
      (mina, minaPhone),
    ]),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'returning again after cancelling counts down to the next chat again',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => fakeAsync((async) {
      openMarkAndReturn(cubit, async);
      cubit
        ..cancelNextChatCountdown()
        ..maybeStartNextChatCountdownOnReturn();
      async.elapse(MessageRunCubit.nextChatDelay);
    }),
    verify: (_) => fixture.verifyOnlyChatsOpenedInOrder([
      (mark, markPhone),
      (mina, minaPhone),
    ]),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a countdown restarted after cancelling takes its whole time',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => fakeAsync((async) {
      openMarkAndReturn(cubit, async);
      cubit
        ..cancelNextChatCountdown()
        ..maybeStartNextChatCountdownOnReturn();
      async.elapse(MessageRunCubit.nextChatDelay - oneSecond);
    }),
    verify: (_) => fixture.verifyOnlyChatsOpenedInOrder([(mark, markPhone)]),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'returning twice restarts the countdown instead of running two',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => fakeAsync((async) {
      openMarkAndReturn(cubit, async);
      async.elapse(oneSecond);
      cubit.maybeStartNextChatCountdownOnReturn();
      async.elapse(MessageRunCubit.nextChatDelay - oneSecond);
    }),
    verify: (_) => fixture.verifyOnlyChatsOpenedInOrder([(mark, markPhone)]),
  );

  final interruptions = <String, void Function(MessageRunCubit cubit)>{
    'cancelling': (cubit) => cubit.cancelNextChatCountdown(),
    'answering sent': (cubit) => cubit.confirmSentAndShowNext(),
    'answering not sent': (cubit) => cubit.markNotSentAndShowNext(),
    'stopping': (cubit) => cubit.stop(),
    'turning off opening the next chat': (cubit) =>
        cubit.setOpensNextChatOnReturn(isEnabled: false),
  };

  for (final MapEntry(key: interruption, value: interrupt)
      in interruptions.entries) {
    blocTest<MessageRunCubit, MessageRunState>(
      '$interruption during the countdown keeps the next chat closed',
      build: () => fixture.buildCubit(),
      seed: () => fixture.sendingTemplateTo(
        recipients: [
          fixture.recipientOf(mark, [markPhone]),
          fixture.recipientOf(mina, [minaPhone]),
          fixture.recipientOf(peter, [minaOtherPhone]),
        ],
        opensNextChatOnReturn: true,
      ),
      act: (cubit) => fakeAsync((async) {
        openMarkAndReturn(cubit, async);
        interrupt(cubit);
        async.elapse(MessageRunCubit.nextChatDelay);
      }),
      verify: (_) => fixture.verifyOnlyChatsOpenedInOrder([(mark, markPhone)]),
    );
  }

  blocTest<MessageRunCubit, MessageRunState>(
    'closing during the countdown keeps the next chat closed',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) async {
      final async = FakeAsync()
        ..run((async) => openMarkAndReturn(cubit, async));
      await cubit.close();
      async.elapse(MessageRunCubit.nextChatDelay);
    },
    verify: (_) => fixture.verifyOnlyChatsOpenedInOrder([(mark, markPhone)]),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'skipping while the next chat opens on its own keeps the person after it '
    'pending even on the same phone',
    build: () => fixture.buildCubit(),
    seed: () {
      const sharedPhone = minaPhone;

      return fixture.sendingTemplateTo(
        recipients: [
          fixture.recipientOf(mark, [markPhone]),
          fixture.recipientOf(mina, [sharedPhone]),
          fixture.recipientOf(peter, [sharedPhone]),
        ],
        opensNextChatOnReturn: true,
      );
    },
    act: (cubit) => fakeAsync((async) {
      openMarkAndReturn(cubit, async);
      final gate = fixture.holdWhatsappLaunches();
      async.elapse(MessageRunCubit.nextChatDelay);
      cubit.skipCurrent();
      gate.complete(true);
      async.flushMicrotasks();
    }),
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.current.person.id, peter.id);
      expect(state.current.status, RecipientStatus.pending);
      expect(state.chatState, CurrentChatState.unopened);
    },
  );
}
