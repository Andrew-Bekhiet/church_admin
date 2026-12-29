import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_account_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_account_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notice.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

void main() {
  group('ServantAccountCubit failures', () {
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
    const pref = NotificationPref(
      kind: 'tree_reminder',
      enabled: true,
      time: '08:00',
    );
    const nextCursor = 'cursor-2';
    final shownAccount = ServantAccountLoaded(
      followers: const [follower],
      inbox: InboxPage(
        items: [unreadItem],
        nextCursor: nextCursor,
        unreadCount: 1,
      ),
      prefs: const [pref],
      itemReminders: const [],
    );
    const networkFailure = CoreNetworkException(message: 'SocketException');
    const refusal = CoreForbiddenException(message: 'Not yours');

    ServantAccountCubit buildCubit() =>
        ServantAccountCubit(notebookApi: notebookApi, bootstrap: bootstrap);

    /// Lets the load the profile starts finish before the action under test.
    Future<void> afterLoad(Future<void> Function() action) async {
      await pumpEventQueue();
      await action();
    }

    /// [shownAccount] still shown, with [error] told over it.
    Matcher toldOverShownAccount(CoreApiException error) =>
        isA<ServantAccountNotified>()
            .having(ServantAccountLoaded.from, 'account shown', shownAccount)
            .having(
              (s) => s.notice,
              'notice',
              isA<ServantActionFailed>().having((n) => n.error, 'error', error),
            );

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
      ).thenAnswer((_) async => shownAccount.followers);
      when(
        () => notebookApi.getInbox(profile.id),
      ).thenAnswer((_) async => shownAccount.inbox);
      when(
        () => notebookApi.getNotificationPrefs(profile.id),
      ).thenAnswer((_) async => shownAccount.prefs);
      when(
        () => notebookApi.getItemReminders(profile.id),
      ).thenAnswer((_) async => shownAccount.itemReminders);
    });

    blocTest<ServantAccountCubit, ServantAccountState>(
      'a reload that fails keeps the account shown and says why',
      build: buildCubit,
      act: (cubit) => afterLoad(() {
        when(
          () => notebookApi.getFollowers(profile.id),
        ).thenThrow(networkFailure);

        return cubit.load();
      }),
      skip: 1,
      expect: () => [toldOverShownAccount(networkFailure)],
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'an inbox item the Core refuses to mark read stays unread and says why',
      setUp: () => when(
        () => notebookApi.markInboxItemRead(
          profileId: profile.id,
          itemId: unreadItem.id,
          opId: any(named: 'opId'),
        ),
      ).thenThrow(refusal),
      build: buildCubit,
      act: (cubit) => afterLoad(() => cubit.markInboxRead(unreadItem)),
      skip: 1,
      expect: () => [toldOverShownAccount(refusal)],
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'an inbox page that fails to load stops loading, keeps the inbox shown '
      'and says why',
      setUp: () => when(
        () => notebookApi.getInbox(profile.id, cursor: nextCursor),
      ).thenThrow(networkFailure),
      build: buildCubit,
      act: (cubit) => afterLoad(cubit.loadMoreInbox),
      skip: 1,
      expect: () => [
        shownAccount.copyWith(isLoadingMoreInbox: true),
        toldOverShownAccount(networkFailure),
      ],
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'a notification preference the Core refuses stays as it was and says why',
      setUp: () => when(
        () => notebookApi.updateNotificationPrefs(
          profileId: profile.id,
          opId: any(named: 'opId'),
          items: any(named: 'items'),
        ),
      ).thenThrow(refusal),
      build: buildCubit,
      act: (cubit) => afterLoad(() => cubit.setPrefEnabled(pref, false)),
      skip: 1,
      expect: () => [toldOverShownAccount(refusal)],
    );
  });
}
