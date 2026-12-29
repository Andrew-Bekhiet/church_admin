import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:flutter_test/flutter_test.dart';

import 'message_run_cubit_fixture.dart';

void main() {
  final mina = MessageRunCubitFixture.mina;
  final mark = MessageRunCubitFixture.mark;
  final peter = MessageRunCubitFixture.peter;
  const minaPhone = MessageRunCubitFixture.minaPhone;
  const minaOtherPhone = MessageRunCubitFixture.minaOtherPhone;
  const markPhone = MessageRunCubitFixture.markPhone;
  const peterPhone = PhoneContact(id: 'c4', phone: '01000000004');
  const peterOldPhone = PhoneContact(id: 'c5', phone: '01000000005');

  late MessageRunCubitFixture fixture;

  setUp(() => fixture = MessageRunCubitFixture());

  Iterable<BulkMessageRunFinish> trackedRunFinishes() =>
      fixture.analytics.trackedEventsOf<BulkMessageRunFinish>();

  blocTest<MessageRunCubit, MessageRunState>(
    'after the last person with a phone the pass ends with each outcome',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, []),
      ],
    ),
    act: (cubit) async {
      await cubit.openCurrentChat();
      cubit
        ..confirmSentAndShowNext()
        ..skipCurrent();
    },
    verify: (cubit) {
      final passEnded = cubit.state as MessageRunPassEnded;
      expect(passEnded.recipients.map((recipient) => recipient.status), [
        RecipientStatus.sent,
        RecipientStatus.skipped,
        RecipientStatus.pending,
      ]);
      expect(passEnded.hasRemaining, isFalse);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'stopping ends the pass early',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, []),
      ],
    ),
    act: (cubit) => cubit.stop(),
    verify: (cubit) =>
        expect((cubit.state as MessageRunPassEnded).hasRemaining, isTrue),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'leaving tracks the run once',
    build: () => fixture.buildCubit(),
    seed: () => MessageRunComposing(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, []),
      ],
      opensNextChatOnReturn: false,
      canUseFallbackChannel: false,
    ),
    act: (cubit) async {
      cubit
        ..saveTextAndStart(fixture.template)
        ..stop();
      await cubit.close();
    },
    verify: (_) => expect(trackedRunFinishes(), hasLength(1)),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'leaving in the middle of a pass tracks who was sent and who remained',
    build: () => fixture.buildCubit(),
    seed: () => MessageRunComposing(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, [minaOtherPhone]),
      ],
      opensNextChatOnReturn: false,
      canUseFallbackChannel: false,
    ),
    act: (cubit) async {
      cubit.saveTextAndStart(fixture.template);
      await cubit.openCurrentChat();
      await cubit.close();
    },
    verify: (_) {
      final properties = trackedRunFinishes().single.properties;
      expect(properties['sent_count'], 1);
      expect(properties['remaining_count'], 2);
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'leaving a resumed run tracks both passes',
    build: () => fixture.buildCubit(),
    seed: () => MessageRunComposing(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, []),
      ],
      opensNextChatOnReturn: false,
      canUseFallbackChannel: false,
    ),
    act: (cubit) async {
      cubit
        ..saveTextAndStart(fixture.template)
        ..stop()
        ..resume();
      await cubit.close();
    },
    verify: (_) =>
        expect(trackedRunFinishes().single.properties['pass_count'], 2),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'leaving tracks that the next chat opened on return',
    build: () => fixture.buildCubit(),
    seed: () => MessageRunComposing(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, []),
      ],
      opensNextChatOnReturn: true,
      canUseFallbackChannel: false,
    ),
    act: (cubit) async {
      cubit
        ..saveTextAndStart(fixture.template)
        ..stop();
      await cubit.close();
    },
    verify: (_) => expect(
      trackedRunFinishes().single.properties['opens_next_chat_on_return'],
      isTrue,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'leaving before sending starts tracks no run',
    build: () => fixture.buildCubit(),
    seed: () => MessageRunComposing(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
        fixture.recipientOf(peter, []),
      ],
      opensNextChatOnReturn: false,
      canUseFallbackChannel: false,
    ),
    act: (cubit) => cubit.close(),
    verify: (_) => expect(trackedRunFinishes(), isEmpty),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'marking a person who was not sent changes nothing',
    build: () => fixture.buildCubit(),
    seed: () => fixture.sendingTemplateTo(
      recipients: [
        fixture.recipientOf(mark, [markPhone]),
        fixture.recipientOf(mina, [minaPhone]),
      ],
    ),
    act: (cubit) => cubit
      ..skipCurrent()
      ..stop()
      ..markNotSentIfSent(mark),
    verify: (cubit) => expect(
      (cubit.state as MessageRunPassEnded).recipients.first.status,
      RecipientStatus.skipped,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a refetched phone gives that person a number and keeps their outcome '
    'and message',
    build: () => fixture.buildCubit(),
    seed: () => MessageRunPassEnded(
      recipients: [
        fixture.recipientOf(mark, [markPhone]).asSent(),
        fixture
            .recipientOf(peter, [])
            .withCustomizedMessage('مساء الخير')
            .copyWith(status: RecipientStatus.skipped),
      ],
      opensNextChatOnReturn: false,
      canUseFallbackChannel: false,
    ),
    act: (cubit) async {
      fixture.personsDAO.personsWithPhoneContacts = [
        peter.copyWith(contacts: [peterPhone]),
      ];
      await cubit.refetchPhonesOf(peter);
    },
    verify: (cubit) {
      final refetched = (cubit.state as MessageRunPassEnded).recipients.last;
      expect(
        (
          refetched.selectedPhone,
          refetched.message,
          refetched.isMessageCustomized,
          refetched.status,
        ),
        (peterPhone, 'مساء الخير', true, RecipientStatus.skipped),
      );
    },
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'when two phone refetches overlap the newer one wins even if it '
    'returns first',
    build: () => fixture.buildCubit(),
    seed: () => MessageRunPassEnded(
      recipients: [fixture.recipientOf(peter, [])],
      opensNextChatOnReturn: false,
      canUseFallbackChannel: false,
    ),
    act: (cubit) async {
      final olderGate = Completer<void>();
      final newerGate = Completer<void>();
      fixture.personsDAO.phoneContactsGate = olderGate;
      final olderRefetch = cubit.refetchPhonesOf(peter);
      fixture.personsDAO.phoneContactsGate = newerGate;
      final newerRefetch = cubit.refetchPhonesOf(peter);

      fixture.personsDAO.personsWithPhoneContacts = [
        peter.copyWith(contacts: [peterPhone]),
      ];
      newerGate.complete();
      await newerRefetch;

      fixture.personsDAO.personsWithPhoneContacts = [
        peter.copyWith(contacts: [peterOldPhone]),
      ];
      olderGate.complete();
      await olderRefetch;
    },
    verify: (cubit) => expect(
      (cubit.state as MessageRunPassEnded).recipients.single.selectedPhone,
      peterPhone,
    ),
  );

  blocTest<MessageRunCubit, MessageRunState>(
    'a failed phone refetch leaves the summary as it was',
    build: () => fixture.buildCubit(),
    seed: () => MessageRunPassEnded(
      recipients: [fixture.recipientOf(peter, [])],
      opensNextChatOnReturn: false,
      canUseFallbackChannel: false,
    ),
    act: (cubit) async {
      fixture.personsDAO.phoneContactsError = Exception('offline');
      await cubit.refetchPhonesOf(peter);
    },
    expect: () => <MessageRunState>[],
  );
}
