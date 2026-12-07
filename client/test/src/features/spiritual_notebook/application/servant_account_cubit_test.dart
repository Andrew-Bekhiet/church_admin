import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

void main() {
  group('ServantAccountCubit', () {
    late MockCoreNotebookApi notebookApi;
    late MockSpiritualNotebookBootstrapCubit bootstrap;

    const profile = CoreProfile(
      id: 'profile-1',
      displayName: 'مينا',
      role: CoreProfileRole.self,
      features: {},
      pinProtected: false,
    );
    const follower = FollowerView(
      name: 'أبونا مرقس',
      role: FollowerRole.priest,
      permissions: [CoreServantPermission.view],
    );
    final unreadItem = InboxItem(
      id: 'inbox-1',
      kind: 'encouragement',
      title: 'رسالة تشجيع',
      body: 'ربنا يباركك',
      data: const {},
      createdAt: DateTime.utc(2026, 12),
    );
    final readItem = InboxItem(
      id: unreadItem.id,
      kind: unreadItem.kind,
      title: unreadItem.title,
      body: unreadItem.body,
      data: unreadItem.data,
      createdAt: unreadItem.createdAt,
      readAt: DateTime.utc(2026, 12, 1, 12),
    );
    final secondPageItem = InboxItem(
      id: 'inbox-2',
      kind: 'item_reminder',
      title: 'تذكير يومي',
      body: 'وقت صلاة باكر',
      data: const {},
      createdAt: DateTime.utc(2026, 11, 30),
    );
    const pref = NotificationPref(
      kind: 'tree_reminder',
      enabled: true,
      time: '08:00',
    );
    const itemReminder = ItemReminder(
      key: 'prayer_prime',
      enabled: true,
      time: '07:00',
      defaultTime: '07:00',
    );
    const claimCode = ClaimCodeResult(code: 'AB12CD');
    const emptyInbox = InboxPage(items: [], unreadCount: 0);
    const networkFailure = CoreNetworkException(message: 'SocketException');

    ServantAccountCubit buildCubit() =>
        ServantAccountCubit(notebookApi: notebookApi, bootstrap: bootstrap);

    /// Lets the load the profile starts finish before the action under test.
    Future<void> afterLoad(Future<void> Function() action) async {
      await pumpEventQueue();
      await action();
    }

    void stubClaimCode(Future<ClaimCodeResult> Function() answer) => when(
      () => notebookApi.createClaimCode(
        profileId: profile.id,
        opId: any(named: 'opId'),
      ),
    ).thenAnswer((_) => answer());

    setUp(() {
      notebookApi = MockCoreNotebookApi();
      bootstrap = MockSpiritualNotebookBootstrapCubit();
      whenListen(
        bootstrap,
        const Stream<SpiritualNotebookBootstrapState>.empty(),
        initialState: const SpiritualNotebookBootstrapLoaded(
          cohorts: [],
          profile: profile,
        ),
      );
      when(
        () => notebookApi.getFollowers(profile.id),
      ).thenAnswer((_) async => const []);
      when(
        () => notebookApi.getInbox(profile.id),
      ).thenAnswer((_) async => emptyInbox);
      when(
        () => notebookApi.getNotificationPrefs(profile.id),
      ).thenAnswer((_) async => const []);
      when(
        () => notebookApi.getItemReminders(profile.id),
      ).thenAnswer((_) async => const []);
    });

    blocTest<ServantAccountCubit, ServantAccountState>(
      'loads followers, inbox, notification prefs and item reminders for the '
      'bootstrap profile',
      setUp: () {
        when(
          () => notebookApi.getFollowers(profile.id),
        ).thenAnswer((_) async => const [follower]);
        when(() => notebookApi.getInbox(profile.id)).thenAnswer(
          (_) async => InboxPage(
            items: [unreadItem],
            nextCursor: 'cursor-2',
            unreadCount: 1,
          ),
        );
        when(
          () => notebookApi.getNotificationPrefs(profile.id),
        ).thenAnswer((_) async => const [pref]);
        when(
          () => notebookApi.getItemReminders(profile.id),
        ).thenAnswer((_) async => const [itemReminder]);
      },
      build: buildCubit,
      act: (_) => pumpEventQueue(),
      verify: (cubit) => expect(
        cubit.state,
        ServantAccountLoaded(
          followers: const [follower],
          inbox: InboxPage(
            items: [unreadItem],
            nextCursor: 'cursor-2',
            unreadCount: 1,
          ),
          prefs: const [pref],
          itemReminders: const [itemReminder],
        ),
      ),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'a first load that fails says why',
      setUp: () => when(
        () => notebookApi.getFollowers(profile.id),
      ).thenThrow(networkFailure),
      build: buildCubit,
      act: (_) => pumpEventQueue(),
      verify: (cubit) =>
          expect(cubit.state, const ServantAccountLoadFailed(networkFailure)),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'loading again after a failed load shows the account',
      setUp: () => when(
        () => notebookApi.getFollowers(profile.id),
      ).thenThrow(networkFailure),
      build: buildCubit,
      act: (cubit) => afterLoad(() {
        when(
          () => notebookApi.getFollowers(profile.id),
        ).thenAnswer((_) async => const [follower]);

        return cubit.load();
      }),
      expect: () => const [
        ServantAccountLoadFailed(networkFailure),
        ServantAccountLoading(),
        ServantAccountLoaded(
          followers: [follower],
          inbox: emptyInbox,
          prefs: [],
          itemReminders: [],
        ),
      ],
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'loading more inbox appends the next page from the current cursor',
      setUp: () {
        when(() => notebookApi.getInbox(profile.id)).thenAnswer(
          (_) async => InboxPage(
            items: [unreadItem],
            nextCursor: 'cursor-2',
            unreadCount: 1,
          ),
        );
        when(
          () => notebookApi.getInbox(profile.id, cursor: 'cursor-2'),
        ).thenAnswer(
          (_) async => InboxPage(items: [secondPageItem], unreadCount: 2),
        );
      },
      build: buildCubit,
      act: (cubit) => afterLoad(cubit.loadMoreInbox),
      verify: (cubit) => expect(
        cubit.state,
        ServantAccountLoaded(
          followers: const [],
          inbox: InboxPage(items: [unreadItem, secondPageItem], unreadCount: 2),
          prefs: const [],
          itemReminders: const [],
        ),
      ),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'reading an inbox item twice quickly counts it read once',
      setUp: () {
        when(() => notebookApi.getInbox(profile.id)).thenAnswer(
          (_) async => InboxPage(items: [unreadItem], unreadCount: 1),
        );
        when(
          () => notebookApi.markInboxItemRead(
            profileId: profile.id,
            itemId: unreadItem.id,
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async => readItem);
      },
      build: buildCubit,
      act: (cubit) => afterLoad(() async {
        final first = cubit.markInboxRead(unreadItem);
        await cubit.markInboxRead(unreadItem);
        await first;
      }),
      verify: (cubit) => expect(
        (cubit.state as ServantAccountLoaded).inbox,
        InboxPage(items: [readItem], unreadCount: 0),
      ),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'a second tap while a claim code is on its way asks for no second code',
      setUp: () => stubClaimCode(() async => claimCode),
      build: buildCubit,
      act: (cubit) => afterLoad(() async {
        final first = cubit.generateClaimCode();
        await cubit.generateClaimCode();
        await first;
      }),
      verify: (_) => verify(
        () => notebookApi.createClaimCode(
          profileId: profile.id,
          opId: any(named: 'opId'),
        ),
      ).called(1),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'the claim code the Core makes is shown',
      setUp: () => stubClaimCode(() async => claimCode),
      build: buildCubit,
      act: (cubit) => afterLoad(cubit.generateClaimCode),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantAccountLoaded>()
            .having((s) => s.claimCode, 'claimCode', claimCode)
            .having(
              (s) => s.isGeneratingClaimCode,
              'isGeneratingClaimCode',
              isFalse,
            ),
      ),
    );

    for (final (name, lostAnswer) in const [
      ('no network', CoreNetworkException(message: 'Offline')),
      (
        'a server error',
        CoreServerException(
          code: 'internal_error',
          message: 'Down',
          statusCode: 500,
        ),
      ),
    ]) {
      blocTest<ServantAccountCubit, ServantAccountState>(
        'a claim code asked again after $name reuses its op_id',
        setUp: () {
          int calls = 0;
          stubClaimCode(() async {
            calls++;
            if (calls == 1) throw lostAnswer;

            return claimCode;
          });
        },
        build: buildCubit,
        act: (cubit) => afterLoad(() async {
          await cubit.generateClaimCode();
          await cubit.generateClaimCode();
        }),
        verify: (_) {
          final opIds = verify(
            () => notebookApi.createClaimCode(
              profileId: profile.id,
              opId: captureAny(named: 'opId'),
            ),
          ).captured;
          expect(opIds, hasLength(2));
          expect(opIds.toSet(), hasLength(1));
        },
      );
    }

    blocTest<ServantAccountCubit, ServantAccountState>(
      'switching a notification preference off shows the Core answer',
      setUp: () {
        when(
          () => notebookApi.getNotificationPrefs(profile.id),
        ).thenAnswer((_) async => const [pref]);
        when(
          () => notebookApi.updateNotificationPrefs(
            profileId: profile.id,
            opId: any(named: 'opId'),
            items: [
              NotificationPref(
                kind: pref.kind,
                enabled: false,
                time: pref.time,
              ),
            ],
          ),
        ).thenAnswer(
          (invocation) async =>
              invocation.namedArguments[#items] as List<NotificationPref>,
        );
      },
      build: buildCubit,
      act: (cubit) => afterLoad(() => cubit.setPrefEnabled(pref, false)),
      verify: (cubit) => expect(
        (cubit.state as ServantAccountLoaded).prefs.single.enabled,
        isFalse,
      ),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'switching an item reminder off shows the Core answer',
      setUp: () {
        when(
          () => notebookApi.getItemReminders(profile.id),
        ).thenAnswer((_) async => const [itemReminder]);
        when(
          () => notebookApi.updateItemReminders(
            profileId: profile.id,
            opId: any(named: 'opId'),
            items: [
              ItemReminder(
                key: itemReminder.key,
                enabled: false,
                time: itemReminder.time,
                defaultTime: itemReminder.defaultTime,
              ),
            ],
          ),
        ).thenAnswer(
          (invocation) async =>
              invocation.namedArguments[#items] as List<ItemReminder>,
        );
      },
      build: buildCubit,
      act: (cubit) =>
          afterLoad(() => cubit.setItemReminderEnabled(itemReminder, false)),
      verify: (cubit) => expect(
        (cubit.state as ServantAccountLoaded).itemReminders.single.enabled,
        isFalse,
      ),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'the same failure twice in a row is told twice',
      setUp: () => when(
        () => notebookApi.updateItemReminders(
          profileId: profile.id,
          opId: any(named: 'opId'),
          items: any(named: 'items'),
        ),
      ).thenThrow(networkFailure),
      build: buildCubit,
      act: (cubit) => afterLoad(() async {
        await cubit.setItemReminderEnabled(itemReminder, false);
        await cubit.setItemReminderEnabled(itemReminder, false);
      }),
      skip: 1,
      expect: () => [
        for (int i = 0; i < 2; i++)
          isA<ServantAccountNotified>().having(
            (s) => s.notice,
            'notice',
            isA<ServantActionFailed>().having(
              (n) => n.error,
              'error',
              networkFailure,
            ),
          ),
      ],
    );
  });
}
