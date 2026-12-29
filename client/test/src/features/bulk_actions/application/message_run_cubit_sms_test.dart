import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/services/sms_composer_api.g.dart';
import 'package:church_admin/src/features/bulk_actions/application/current_chat_state.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:fake_async/fake_async.dart';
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
  const oneSecond = Duration(seconds: 1);

  late MessageRunCubitFixture fixture;

  setUp(() => fixture = MessageRunCubitFixture());

  Future<SmsComposeResult> composingTo(Person person, PhoneContact contact) =>
      fixture.smsComposer.composeSms(
        MessageRunCubitFixture.phoneNumbers.formatInternational(contact.phone),
        fixture.template.renderFor(person),
      );

  void openAndSettle(MessageRunCubit cubit, FakeAsync async) {
    unawaited(cubit.openCurrentChat());
    async.flushMicrotasks();
  }

  blocTest<MessageRunCubit, MessageRunState>(
    'a message sent from the iOS sheet counts as sent and shows the next '
    'person ready',
    setUp: () => fixture.stubSmsCompose(SmsComposeResult.sent),
    build: () => fixture.buildCubit(channel: fixture.iosSmsChannel),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
    ),
    act: (cubit) => cubit.openCurrentChat(),
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.recipients.first.status, RecipientStatus.sent);
      expect(state.current.person.id, mina.id);
      expect(state.chatState, CurrentChatState.unopened);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a message sent from the iOS sheet does not count down to the next one '
    'unless opening the next on return is on',
    setUp: () => fixture.stubSmsCompose(SmsComposeResult.sent),
    build: () => fixture.buildCubit(channel: fixture.iosSmsChannel),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
    ),
    act: (cubit) => cubit.openCurrentChat(),
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).secondsBeforeNextChat,
      isNull,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a message cancelled in the iOS sheet counts as not sent and shows the '
    'next person ready',
    setUp: () => fixture.stubSmsCompose(SmsComposeResult.cancelled),
    build: () => fixture.buildCubit(channel: fixture.iosSmsChannel),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
    ),
    act: (cubit) => cubit.openCurrentChat(),
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.recipients.first.status, RecipientStatus.notSent);
      expect(state.current.person.id, mina.id);
      expect(state.chatState, CurrentChatState.unopened);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a message sent from the iOS sheet on the last person ends the pass',
    setUp: () => fixture.stubSmsCompose(SmsComposeResult.sent),
    build: () => fixture.buildCubit(channel: fixture.iosSmsChannel),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
      ],
    ),
    act: (cubit) => cubit.openCurrentChat(),
    verify: (cubit) => expect(
      (cubit.state as MessageRunPassEnded).recipients.single.status,
      RecipientStatus.sent,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'after a message sent from the iOS sheet the next one opens when the '
    'countdown ends',
    setUp: () => fixture.stubSmsCompose(SmsComposeResult.sent),
    build: () => fixture.buildCubit(channel: fixture.iosSmsChannel),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [peterPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => fakeAsync((async) {
      openAndSettle(cubit, async);
      async.elapse(MessageRunCubit.nextChatDelay);
    }),
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(
        cubit,
      ).recipients.map((recipient) => recipient.status),
      [RecipientStatus.sent, RecipientStatus.sent, RecipientStatus.pending],
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'after a message sent from the iOS sheet the next one does not open '
    'before the countdown ends',
    setUp: () => fixture.stubSmsCompose(SmsComposeResult.sent),
    build: () => fixture.buildCubit(channel: fixture.iosSmsChannel),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => fakeAsync((async) {
      openAndSettle(cubit, async);
      async.elapse(MessageRunCubit.nextChatDelay - oneSecond);
    }),
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.recipients.last.status, RecipientStatus.pending);
      expect(state.secondsBeforeNextChat, 1);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a message cancelled in the iOS sheet does not count down to the next one',
    setUp: () => fixture.stubSmsCompose(SmsComposeResult.cancelled),
    build: () => fixture.buildCubit(channel: fixture.iosSmsChannel),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => cubit.openCurrentChat(),
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).secondsBeforeNextChat,
      isNull,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'opening the next message during the countdown stops the countdown',
    setUp: () {
      when(
        () => composingTo(mark, markPhone),
      ).thenAnswer((_) async => SmsComposeResult.sent);
      when(
        () => composingTo(mina, minaPhone),
      ).thenAnswer((_) => Completer<SmsComposeResult>().future);
    },
    build: () => fixture.buildCubit(channel: fixture.iosSmsChannel),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => fakeAsync((async) {
      openAndSettle(cubit, async);
      async.elapse(oneSecond);
      openAndSettle(cubit, async);
    }),
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).secondsBeforeNextChat,
      isNull,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'skipping the next person during the countdown keeps the one after it '
    'from opening',
    setUp: () => fixture.stubSmsCompose(SmsComposeResult.sent),
    build: () => fixture.buildCubit(channel: fixture.iosSmsChannel),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [peterPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) => fakeAsync((async) {
      openAndSettle(cubit, async);
      async.elapse(oneSecond);
      cubit.skipCurrent();
      async.elapse(MessageRunCubit.nextChatDelay);
    }),
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.current.person.id, peter.id);
      expect(state.chatState, CurrentChatState.unopened);
    },
  );
}
