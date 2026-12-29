import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/bulk_actions/application/current_chat_state.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:flutter_test/flutter_test.dart';

import 'message_run_cubit_fixture.dart';

void main() {
  final mina = MessageRunCubitFixture.mina;
  final mark = MessageRunCubitFixture.mark;
  final peter = MessageRunCubitFixture.peter;
  const minaPhone = MessageRunCubitFixture.minaPhone;
  const minaOtherPhone = MessageRunCubitFixture.minaOtherPhone;
  const markPhone = MessageRunCubitFixture.markPhone;

  late MessageRunCubitFixture fixture;

  setUp(() => fixture = MessageRunCubitFixture());

  blocTest<MessageRunCubit, MessageRunState>(
    'returning from a chat keeps that person current until the servant answers',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit.maybeStartNextChatCountdownOnReturn();
    },
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.current.person.id, mark.id);
      expect(state.chatState, CurrentChatState.open);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'answering sent keeps the person sent and shows the next one ready',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit.confirmSentAndShowNext();
    },
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.recipients.first.status, RecipientStatus.sent);
      expect(state.current.person.id, mina.id);
      expect(state.chatState, CurrentChatState.unopened);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'answering sent opens no chat',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit.confirmSentAndShowNext();
    },
    verify: (_) => fixture.verifyOnlyChatsOpenedInOrder([(mark, markPhone)]),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'answering not sent marks the person not sent and shows the next one',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit.markNotSentAndShowNext();
    },
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.recipients.first.status, RecipientStatus.notSent);
      expect(state.current.person.id, mina.id);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'answering for the last person ends the pass',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(peter, []),
      ],
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit.markNotSentAndShowNext();
    },
    verify: (cubit) => expect(cubit.state, isA<MessageRunPassEnded>()),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'answering sent after a failed open changes nothing',
    build: () {
      fixture.stubWhatsappLaunch(() async => false);

      return fixture.buildCubit();
    },
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit.confirmSentAndShowNext();
    },
    verify: (cubit) {
      final current = MessageRunCubitFixture.sendingStateOf(cubit).current;
      expect(current.person.id, mark.id);
      expect(current.status, RecipientStatus.openFailed);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'answering not sent after a failed open changes nothing',
    build: () {
      fixture.stubWhatsappLaunch(() async => false);

      return fixture.buildCubit();
    },
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit.markNotSentAndShowNext();
    },
    verify: (cubit) {
      final current = MessageRunCubitFixture.sendingStateOf(cubit).current;
      expect(current.person.id, mark.id);
      expect(current.status, RecipientStatus.openFailed);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'an opened chat cannot be skipped',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit.skipCurrent();
    },
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.current.person.id, mark.id);
      expect(state.current.status, RecipientStatus.sent);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'the number of an opened chat cannot be changed',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mina, [minaPhone, minaOtherPhone]),
      ],
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit.selectPhone(minaOtherPhone);
    },
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).current.selectedPhone,
      minaPhone,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'picking another number after a failed open makes the person ready again',
    build: () {
      fixture.stubWhatsappLaunch(() async => false);

      return fixture.buildCubit();
    },
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mina, [minaPhone, minaOtherPhone]),
        fixture.recipientOf(mark, [markPhone]),
      ],
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit.selectPhone(minaOtherPhone);
    },
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).chatState,
      CurrentChatState.unopened,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'skipping after picking another number keeps the failed open on record',
    build: () {
      fixture.stubWhatsappLaunch(() async => false);

      return fixture.buildCubit();
    },
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mina, [minaPhone, minaOtherPhone]),
        fixture.recipientOf(mark, [markPhone]),
      ],
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit
        ..selectPhone(minaOtherPhone)
        ..skipCurrent();
    },
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.current.person.id, mark.id);
      expect(state.recipients.first.status, RecipientStatus.openFailed);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'returning after a failed open starts no countdown',
    build: () {
      fixture.stubWhatsappLaunch(() async => false);

      return fixture.buildCubit();
    },
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
      opensNextChatOnReturn: true,
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit.maybeStartNextChatCountdownOnReturn();
    },
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).secondsBeforeNextChat,
      isNull,
    ),
  );
}
