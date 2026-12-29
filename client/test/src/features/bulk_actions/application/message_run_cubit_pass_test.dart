import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/bulk_actions/application/current_chat_state.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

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
    'stopping leaves the current person and the ones after them remaining',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
    ),
    act: (cubit) => cubit
      ..skipCurrent()
      ..stop(),
    verify: (cubit) {
      final passEnded = cubit.state as MessageRunPassEnded;
      expect(passEnded.remaining.map((recipient) => recipient.person.id), [
        mina.id,
        peter.id,
      ]);
      expect(passEnded.hasRemaining, isTrue);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'resuming starts with the first person remaining, not one skipped before',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
    ),
    act: (cubit) => cubit
      ..skipCurrent()
      ..stop()
      ..resume(),
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).current.person.id,
      mina.id,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a resumed pass passes over the people already sent',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit
        ..confirmSentAndShowNext()
        ..stop()
        ..resume();
    },
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).current.person.id,
      mina.id,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'resuming opens the chat with the message edited before the stop',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
    ),
    act: (cubit) async {
      cubit
        ..editCurrentMessage('مساء الخير يا مارك')
        ..stop()
        ..resume();
      await cubit.openCurrentChat();
    },
    verify: (_) => verify(
      () => fixture.launcher.launchWhatsappChat(
        MessageRunCubitFixture.phoneNumbers.formatInternational(
          markPhone.phone,
        ),
        text: 'مساء الخير يا مارك',
      ),
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a chat that opens after its pass was stopped does not count in the '
    'resumed pass',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
    ),
    act: (cubit) async {
      final gate = fixture.holdWhatsappLaunches();
      final opening = cubit.openCurrentChat();
      cubit
        ..stop()
        ..resume();
      gate.complete(true);
      await opening;
    },
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.current.person.id, mark.id);
      expect(state.current.status, RecipientStatus.pending);
      expect(state.chatState, CurrentChatState.unopened);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'the first pass is not a resumed one',
    build: () => fixture.buildCubit(),
    seed: () => MessageRunComposing(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
      opensNextChatOnReturn: false,
      canUseFallbackChannel: false,
    ),
    act: (cubit) => cubit.saveTextAndStart(fixture.template),
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).isResumedPass,
      isFalse,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'resuming starts a resumed pass',
    build: () => fixture.buildCubit(),
    seed: () => MessageRunComposing(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
      opensNextChatOnReturn: false,
      canUseFallbackChannel: false,
    ),
    act: (cubit) => cubit
      ..saveTextAndStart(fixture.template)
      ..stop()
      ..resume(),
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(cubit).isResumedPass,
      isTrue,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a resumed pass holds only the people who remained',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
    ),
    act: (cubit) => cubit
      ..skipCurrent()
      ..stop()
      ..resume(),
    verify: (cubit) => expect(
      MessageRunCubitFixture.sendingStateOf(
        cubit,
      ).passRecipients.map((recipient) => recipient.person.id),
      [mina.id, peter.id],
    ),
  );
}
