import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  group('ServantAccountCubit', () {
    late MockCoreNotebookApi notebookApi;

    const profileId = 'profile-1';
    const follower = FollowerView(
      name: 'أبونا مرقس',
      role: 'priest',
      permissions: ['read'],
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
      id: 'inbox-1',
      kind: 'encouragement',
      title: 'رسالة تشجيع',
      body: 'ربنا يباركك',
      data: const {},
      createdAt: DateTime.utc(2026, 12),
      readAt: DateTime.utc(2026, 12, 1, 12),
    );
    final secondPageItem = InboxItem(
      id: 'inbox-2',
      kind: 'reminder',
      title: 'تذكير يومي',
      body: 'وقت صلاة باكر',
      data: const {},
      createdAt: DateTime.utc(2026, 11, 30),
    );
    const pref = NotificationPref(
      kind: 'daily_reminder',
      enabled: true,
      time: '08:00',
    );
    const toggledPref = NotificationPref(
      kind: 'daily_reminder',
      enabled: false,
      time: '08:00',
    );
    const itemReminder = ItemReminder(
      key: 'prayer_prime',
      enabled: true,
      time: '07:00',
      defaultTime: '07:00',
    );
    const toggledItemReminder = ItemReminder(
      key: 'prayer_prime',
      enabled: false,
      time: '07:00',
      defaultTime: '07:00',
    );
    const claimCode = ClaimCodeResult(code: 'AB12CD');

    setUp(() {
      notebookApi = MockCoreNotebookApi();
    });

    blocTest<ServantAccountCubit, ServantAccountState>(
      'loading populates followers, inbox, notification prefs, and item reminders',
      build: () {
        final page = InboxPage(
          items: [unreadItem],
          nextCursor: 'cursor-2',
          unreadCount: 1,
        );
        when(() => notebookApi.getFollowers(profileId))
            .thenAnswer((_) async => const [follower]);
        when(() => notebookApi.getInbox(profileId))
            .thenAnswer((_) async => page);
        when(() => notebookApi.getNotificationPrefs(profileId))
            .thenAnswer((_) async => const [pref]);
        when(() => notebookApi.getItemReminders(profileId))
            .thenAnswer((_) async => const [itemReminder]);

        return ServantAccountCubit(notebookApi: notebookApi);
      },
      act: (cubit) => cubit.load(profileId),
      expect: () => [
        const ServantAccountState(isLoading: true),
        ServantAccountState(
          followers: const [follower],
          inbox: InboxPage(
            items: [unreadItem],
            nextCursor: 'cursor-2',
            unreadCount: 1,
          ),
          prefs: const [pref],
          itemReminders: const [itemReminder],
        ),
      ],
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'loading more inbox appends the next page using the current cursor and clears loading',
      build: () {
        when(
          () => notebookApi.getInbox(profileId, cursor: 'cursor-2'),
        ).thenAnswer(
          (_) async => InboxPage(
            items: [secondPageItem],
            unreadCount: 2,
          ),
        );

        return ServantAccountCubit(notebookApi: notebookApi);
      },
      seed: () => ServantAccountState(
        inbox: InboxPage(
          items: [unreadItem],
          nextCursor: 'cursor-2',
          unreadCount: 1,
        ),
      ),
      act: (cubit) => cubit.loadMoreInbox(profileId),
      expect: () => [
        ServantAccountState(
          isLoadingMoreInbox: true,
          inbox: InboxPage(
            items: [unreadItem],
            nextCursor: 'cursor-2',
            unreadCount: 1,
          ),
        ),
        ServantAccountState(
          inbox: InboxPage(
            items: [unreadItem, secondPageItem],
            unreadCount: 2,
          ),
        ),
      ],
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'marking an unread inbox item as read updates the item and decrements unreadCount without going below zero',
      build: () {
        when(
          () => notebookApi.markInboxItemRead(
            profileId: profileId,
            itemId: unreadItem.id,
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async => readItem);

        return ServantAccountCubit(notebookApi: notebookApi);
      },
      seed: () => ServantAccountState(
        inbox: InboxPage(
          items: [unreadItem],
          unreadCount: 0,
        ),
      ),
      act: (cubit) => cubit.markInboxRead(profileId, unreadItem),
      expect: () => [
        ServantAccountState(
          inbox: InboxPage(
            items: [readItem],
            unreadCount: 0,
          ),
        ),
      ],
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'generating a claim code stores the returned claim code in state',
      build: () {
        when(
          () => notebookApi.createClaimCode(
            profileId: profileId,
            opId: any(named: 'opId'),
          ),
        ).thenAnswer((_) async => claimCode);

        return ServantAccountCubit(notebookApi: notebookApi);
      },
      act: (cubit) => cubit.generateClaimCode(profileId),
      expect: () => const [ServantAccountState(claimCode: claimCode)],
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'toggling a notification preference updates prefs in state',
      build: () {
        when(
          () => notebookApi.updateNotificationPrefs(
            profileId: profileId,
            opId: any(named: 'opId'),
            items: const [toggledPref],
          ),
        ).thenAnswer((_) async => const [toggledPref]);

        return ServantAccountCubit(notebookApi: notebookApi);
      },
      seed: () => const ServantAccountState(prefs: [pref]),
      act: (cubit) => cubit.togglePref(profileId, pref, false),
      expect: () => const [
        ServantAccountState(prefs: [toggledPref]),
      ],
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'toggling a notification preference emits sanitized userMessage when the API fails',
      build: () {
        when(
          () => notebookApi.updateNotificationPrefs(
            profileId: profileId,
            opId: any(named: 'opId'),
            items: const [toggledPref],
          ),
        ).thenThrow(const CoreNetworkException(message: 'SocketException'));

        return ServantAccountCubit(notebookApi: notebookApi);
      },
      seed: () => const ServantAccountState(prefs: [pref]),
      act: (cubit) => cubit.togglePref(profileId, pref, false),
      expect: () => [
        ServantAccountState(
          prefs: const [pref],
          errorMessage: const CoreNetworkException(message: 'SocketException')
              .userMessage,
        ),
      ],
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'toggling an item reminder updates itemReminders in state',
      build: () {
        when(
          () => notebookApi.updateItemReminders(
            profileId: profileId,
            opId: any(named: 'opId'),
            items: const [toggledItemReminder],
          ),
        ).thenAnswer((_) async => const [toggledItemReminder]);

        return ServantAccountCubit(notebookApi: notebookApi);
      },
      seed: () => const ServantAccountState(itemReminders: [itemReminder]),
      act: (cubit) => cubit.toggleItemReminder(profileId, itemReminder, false),
      expect: () => const [
        ServantAccountState(itemReminders: [toggledItemReminder]),
      ],
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'toggling an item reminder emits sanitized userMessage when the API fails',
      build: () {
        when(
          () => notebookApi.updateItemReminders(
            profileId: profileId,
            opId: any(named: 'opId'),
            items: const [toggledItemReminder],
          ),
        ).thenThrow(
          const CoreServerException(code: 'internal', message: 'db crashed'),
        );

        return ServantAccountCubit(notebookApi: notebookApi);
      },
      seed: () => const ServantAccountState(itemReminders: [itemReminder]),
      act: (cubit) => cubit.toggleItemReminder(profileId, itemReminder, false),
      expect: () => [
        ServantAccountState(
          itemReminders: const [itemReminder],
          errorMessage: const CoreServerException(
            code: 'internal',
            message: 'db crashed',
          ).userMessage,
        ),
      ],
    );
  });
}
