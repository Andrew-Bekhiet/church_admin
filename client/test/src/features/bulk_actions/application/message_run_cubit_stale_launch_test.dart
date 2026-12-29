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
    'a second tap while WhatsApp is opening does not open the chat again',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone, minaOtherPhone]),
      ],
    ),
    act: (cubit) async {
      final gate = fixture.holdWhatsappLaunches();
      final opening = cubit.openCurrentChat();
      await cubit.openCurrentChat();
      gate.complete(true);
      await opening;
    },
    verify: (_) => fixture.verifyOnlyChatsOpenedInOrder([(mark, markPhone)]),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'an edit while WhatsApp is opening is not recorded as the sent message',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
    ),
    act: (cubit) async {
      final gate = fixture.holdWhatsappLaunches();
      final opening = cubit.openCurrentChat();
      cubit.editCurrentMessage('مساء الخير يا مارك');
      gate.complete(true);
      await opening;
    },
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.current.status, RecipientStatus.sent);
      expect(state.current.message, fixture.template.renderFor(mark));
      fixture.verifyOnlyChatsOpenedInOrder([(mark, markPhone)]);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'skipping while WhatsApp is opening keeps the next person current '
    'even on the same phone',
    build: () => fixture.buildCubit(),
    seed: () {
      const sharedPhone = markPhone;

      return fixture.sendingTemplateTo(
        recipients: [
          fixture.recipientOf(mark, [sharedPhone]),
          fixture.recipientOf(peter, [sharedPhone]),
        ],
      );
    },
    act: (cubit) async {
      final gate = fixture.holdWhatsappLaunches();
      final opening = cubit.openCurrentChat();
      cubit.skipCurrent();
      gate.complete(true);
      await opening;
    },
    verify: (cubit) {
      final state = MessageRunCubitFixture.sendingStateOf(cubit);
      expect(state.current.person.id, peter.id);
      expect(state.current.status, RecipientStatus.pending);
      expect(state.chatState, CurrentChatState.unopened);
      expect(state.recipients.first.status, RecipientStatus.skipped);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'choosing another phone while WhatsApp is opening keeps the person pending',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone, minaOtherPhone]),
      ],
      currentIndex: 1,
    ),
    act: (cubit) async {
      final gate = fixture.holdWhatsappLaunches();
      final opening = cubit.openCurrentChat();
      cubit.selectPhone(minaOtherPhone);
      gate.complete(true);
      await opening;
    },
    verify: (cubit) {
      expect(
        MessageRunCubitFixture.sendingStateOf(cubit).current.status,
        RecipientStatus.pending,
      );
      expect(
        MessageRunCubitFixture.sendingStateOf(cubit).chatState,
        CurrentChatState.unopened,
      );
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    "skipping while WhatsApp is opening lets the next person's chat open",
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone, minaOtherPhone]),
      ],
    ),
    act: (cubit) async {
      final gate = fixture.holdWhatsappLaunches();
      final opening = cubit.openCurrentChat();
      cubit.skipCurrent();
      final openingNext = cubit.openCurrentChat();
      gate.complete(true);
      await opening;
      await openingNext;
    },
    verify: (_) => fixture.verifyOnlyChatsOpenedInOrder([
      (mark, markPhone),
      (mina, minaPhone),
    ]),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'stopping while WhatsApp is opening keeps the pass ended',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone, minaOtherPhone]),
      ],
    ),
    act: (cubit) async {
      final gate = fixture.holdWhatsappLaunches();
      final opening = cubit.openCurrentChat();
      cubit.stop();
      gate.complete(true);
      await opening;
    },
    verify: (cubit) => expect(cubit.state, isA<MessageRunPassEnded>()),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a chat opened by a stopped run does not count in the next pass',
    build: () {
      fixture.personsDAO.personsWithPhoneContacts = [
        mark.copyWith(contacts: [markPhone]),
      ];

      return fixture.buildCubit(persons: {mark});
    },
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
      ],
    ),
    act: (cubit) async {
      final gate = fixture.holdWhatsappLaunches();
      final opening = cubit.openCurrentChat();
      cubit.stop();
      await cubit.load();
      cubit.saveTextAndStart(fixture.template);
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
    'closing while WhatsApp is opening ends quietly',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone, minaOtherPhone]),
      ],
    ),
    act: (cubit) async {
      final gate = fixture.holdWhatsappLaunches();
      final opening = cubit.openCurrentChat();
      await cubit.close();
      gate.complete(true);
      await opening;
    },
    expect: () => <MessageRunState>[],
  );
}
