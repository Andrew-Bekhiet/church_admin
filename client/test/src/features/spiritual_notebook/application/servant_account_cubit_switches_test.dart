import 'dart:async';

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
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_reminder.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

void main() {
  group('ServantAccountCubit switches', () {
    late MockCoreNotebookApi notebookApi;
    late MockSpiritualNotebookBootstrapCubit bootstrap;

    /// What the Core holds; a write it takes changes it.
    late List<NotificationPref> corePrefs;
    late List<ItemReminder> coreReminders;

    const profile = CoreProfile(
      id: 'profile-1',
      displayName: 'مينا',
      role: CoreProfileRole.self,
      features: {},
      pinProtected: false,
    );
    const treeReminder = NotificationPref(
      kind: 'tree_reminder',
      enabled: true,
      time: '08:00',
    );
    const medal = NotificationPref(kind: 'medal', enabled: true);
    const primeReminder = ItemReminder(
      key: 'prayer_prime',
      enabled: true,
      time: '07:00',
      defaultTime: '07:00',
    );
    const bibleReminder = ItemReminder(
      key: 'bible',
      enabled: true,
      defaultTime: '21:00',
    );
    const refusal = CoreForbiddenException(message: 'Not yours');
    const offline = CoreNetworkException(message: 'offline');

    ServantAccountCubit buildCubit() =>
        ServantAccountCubit(notebookApi: notebookApi, bootstrap: bootstrap);

    /// Lets the load the profile starts finish before the action under test.
    Future<void> afterLoad(Future<void> Function() action) async {
      await pumpEventQueue();
      await action();
    }

    NotificationPref switchedOff(NotificationPref pref) =>
        NotificationPref(kind: pref.kind, enabled: false, time: pref.time);

    ItemReminder reminderOff(ItemReminder reminder) => ItemReminder(
      key: reminder.key,
      enabled: false,
      time: reminder.time,
      defaultTime: reminder.defaultTime,
    );

    /// The Core's notification preferences: a write saves what it is sent
    /// and answers the whole list as it then stands, once [answerAfter]
    /// lets it go; a kind in [refused] is refused and not saved.
    void stubPrefWrites({
      Map<String, Future<void>> answerAfter = const {},
      Set<String> refused = const {},
    }) =>
        when(
          () => notebookApi.updateNotificationPrefs(
            profileId: profile.id,
            opId: any(named: 'opId'),
            items: any(named: 'items'),
          ),
        ).thenAnswer((invocation) async {
          final sent =
              (invocation.namedArguments[#items] as List<NotificationPref>)
                  .single;
          final isRefused = refused.contains(sent.kind);
          if (!isRefused) {
            corePrefs = [
              for (final pref in corePrefs)
                if (pref.kind == sent.kind) sent else pref,
            ];
          }
          final answer = corePrefs;
          if (answerAfter[sent.kind] case final held?) await held;
          if (isRefused) throw refusal;

          return answer;
        });

    /// The Core's item reminders, answering writes as [stubPrefWrites] does.
    void stubReminderWrites({
      Map<String, Future<void>> answerAfter = const {},
      Set<String> refused = const {},
    }) =>
        when(
          () => notebookApi.updateItemReminders(
            profileId: profile.id,
            opId: any(named: 'opId'),
            items: any(named: 'items'),
          ),
        ).thenAnswer((invocation) async {
          final sent =
              (invocation.namedArguments[#items] as List<ItemReminder>).single;
          final isRefused = refused.contains(sent.key);
          if (!isRefused) {
            coreReminders = [
              for (final reminder in coreReminders)
                if (reminder.key == sent.key) sent else reminder,
            ];
          }
          final answer = coreReminders;
          if (answerAfter[sent.key] case final held?) await held;
          if (isRefused) throw refusal;

          return answer;
        });

    TypeMatcher<ServantAccountNotified> toldOfRefusal() =>
        isA<ServantAccountNotified>().having(
          (s) => s.notice,
          'notice',
          isA<ServantActionFailed>().having((n) => n.error, 'error', refusal),
        );

    setUp(() {
      notebookApi = MockCoreNotebookApi();
      bootstrap = MockSpiritualNotebookBootstrapCubit();
      corePrefs = const [treeReminder, medal];
      coreReminders = const [primeReminder, bibleReminder];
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
      ).thenAnswer((_) async => const InboxPage(items: [], unreadCount: 0));
      when(
        () => notebookApi.getNotificationPrefs(profile.id),
      ).thenAnswer((_) async => corePrefs);
      when(
        () => notebookApi.getItemReminders(profile.id),
      ).thenAnswer((_) async => coreReminders);
    });

    blocTest<ServantAccountCubit, ServantAccountState>(
      'switching a notification preference off shows the Core answer and '
      'leaves the others as they were',
      setUp: stubPrefWrites,
      build: buildCubit,
      act: (cubit) =>
          afterLoad(() => cubit.setPrefEnabled(treeReminder, false)),
      verify: (cubit) => expect(
        (cubit.state as ServantAccountLoaded).prefs,
        [switchedOff(treeReminder), medal],
      ),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'two notification preferences switched quickly both show their switch '
      'when the first answer comes last',
      build: buildCubit,
      act: (cubit) => afterLoad(() async {
        final firstAnswer = Completer<void>();
        stubPrefWrites(answerAfter: {treeReminder.kind: firstAnswer.future});
        final first = cubit.setPrefEnabled(treeReminder, false);
        await cubit.setPrefEnabled(medal, false);
        firstAnswer.complete();
        await first;
      }),
      verify: (cubit) => expect(
        (cubit.state as ServantAccountLoaded).prefs,
        [switchedOff(treeReminder), switchedOff(medal)],
      ),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'a notification preference the Core refuses stays as it was and says '
      'why, while one switched after it shows its switch',
      build: buildCubit,
      act: (cubit) => afterLoad(() async {
        final refusalComes = Completer<void>();
        stubPrefWrites(
          answerAfter: {treeReminder.kind: refusalComes.future},
          refused: {treeReminder.kind},
        );
        final first = cubit.setPrefEnabled(treeReminder, false);
        await cubit.setPrefEnabled(medal, false);
        refusalComes.complete();
        await first;
      }),
      verify: (cubit) => expect(
        cubit.state,
        toldOfRefusal().having(
          (s) => s.prefs,
          'prefs',
          [treeReminder, switchedOff(medal)],
        ),
      ),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'switching an item reminder off shows the Core answer and leaves the '
      'others as they were',
      setUp: stubReminderWrites,
      build: buildCubit,
      act: (cubit) =>
          afterLoad(() => cubit.setItemReminderEnabled(primeReminder, false)),
      verify: (cubit) => expect(
        (cubit.state as ServantAccountLoaded).itemReminders,
        [reminderOff(primeReminder), bibleReminder],
      ),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'two item reminders switched quickly both show their switch when the '
      'first answer comes last',
      build: buildCubit,
      act: (cubit) => afterLoad(() async {
        final firstAnswer = Completer<void>();
        stubReminderWrites(
          answerAfter: {primeReminder.key: firstAnswer.future},
        );
        final first = cubit.setItemReminderEnabled(primeReminder, false);
        await cubit.setItemReminderEnabled(bibleReminder, false);
        firstAnswer.complete();
        await first;
      }),
      verify: (cubit) => expect(
        (cubit.state as ServantAccountLoaded).itemReminders,
        [reminderOff(primeReminder), reminderOff(bibleReminder)],
      ),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'an item reminder the Core refuses stays as it was and says why, while '
      'one switched after it shows its switch',
      build: buildCubit,
      act: (cubit) => afterLoad(() async {
        final refusalComes = Completer<void>();
        stubReminderWrites(
          answerAfter: {primeReminder.key: refusalComes.future},
          refused: {primeReminder.key},
        );
        final first = cubit.setItemReminderEnabled(primeReminder, false);
        await cubit.setItemReminderEnabled(bibleReminder, false);
        refusalComes.complete();
        await first;
      }),
      verify: (cubit) => expect(
        cubit.state,
        toldOfRefusal().having(
          (s) => s.itemReminders,
          'itemReminders',
          [primeReminder, reminderOff(bibleReminder)],
        ),
      ),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'a preference switched off, on and off again with every answer lost '
      'takes a new op_id each time',
      build: buildCubit,
      act: (cubit) => afterLoad(() async {
        when(
          () => notebookApi.updateNotificationPrefs(
            profileId: profile.id,
            opId: any(named: 'opId'),
            items: any(named: 'items'),
          ),
        ).thenThrow(offline);
        for (final enabled in [false, true, false]) {
          await cubit.setPrefEnabled(treeReminder, enabled);
        }
      }),
      verify: (_) => expect(
        verify(
          () => notebookApi.updateNotificationPrefs(
            profileId: profile.id,
            opId: captureAny(named: 'opId'),
            items: any(named: 'items'),
          ),
        ).captured.toSet(),
        hasLength(3),
      ),
    );

    blocTest<ServantAccountCubit, ServantAccountState>(
      'a reminder switched off, on and off again with every answer lost takes '
      'a new op_id each time',
      build: buildCubit,
      act: (cubit) => afterLoad(() async {
        when(
          () => notebookApi.updateItemReminders(
            profileId: profile.id,
            opId: any(named: 'opId'),
            items: any(named: 'items'),
          ),
        ).thenThrow(offline);
        for (final enabled in [false, true, false]) {
          await cubit.setItemReminderEnabled(primeReminder, enabled);
        }
      }),
      verify: (_) => expect(
        verify(
          () => notebookApi.updateItemReminders(
            profileId: profile.id,
            opId: captureAny(named: 'opId'),
            items: any(named: 'items'),
          ),
        ).captured.toSet(),
        hasLength(3),
      ),
    );
  });
}
