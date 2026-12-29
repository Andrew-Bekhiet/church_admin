import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/claim_code_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_reminder.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_account_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_claim_code_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inbox_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_item_reminders_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_prefs_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../support/mock_spiritual_notebook_bootstrap_cubit.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

/// The spinner in the pressed control of the servant's account.
void main() {
  const profile = CoreProfile(
    id: 'profile-1',
    displayName: 'مينا جرجس',
    role: CoreProfileRole.self,
    features: {CoreFeature.notebook},
    pinProtected: false,
  );
  const unread = InboxItem(
    id: 'inbox-1',
    kind: 'encouragement',
    title: 'تشجيع',
    body: 'ربنا يباركك',
    data: {},
  );
  const pref = NotificationPref(kind: 'medal', enabled: true);
  const reminder = ItemReminder(key: 'bible', enabled: true);
  const offline = CoreNetworkException(message: 'Offline');

  late MockCoreNotebookApi notebookApi;
  late MockSpiritualNotebookBootstrapCubit bootstrap;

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
    when(() => notebookApi.getInbox(profile.id)).thenAnswer(
      (_) async => const InboxPage(
        items: [unread],
        unreadCount: 1,
        nextCursor: 'two',
      ),
    );
    when(
      () => notebookApi.getNotificationPrefs(profile.id),
    ).thenAnswer((_) async => const [pref]);
    when(
      () => notebookApi.getItemReminders(profile.id),
    ).thenAnswer((_) async => const [reminder]);
    initGlobalProviderContainer([
      coreNotebookApiProvider.overrideWithValue(notebookApi),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
    ]);
  });

  tearDown(resetGlobalProviderContainer);

  Future<void> open(WidgetTester tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      BlocProvider<SpiritualNotebookBootstrapCubit>.value(
        value: bootstrap,
        child: const ServantAccountScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> show(WidgetTester tester, Key key) async {
    await tester.scrollUntilVisible(
      find.byKey(key),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(key));
    await tester.pumpAndSettle();
  }

  /// Presses [key] twice, waits for the Core, and lets it answer.
  Future<void> waitFor<T>(
    WidgetTester tester, {
    required Key key,
    required Key progress,
    required Completer<T> answer,
    required T result,
    required bool succeeds,
  }) async {
    final size = tester.getSize(find.byKey(key));

    await tester.tap(find.byKey(key));
    await tester.pump();
    await tester.tap(find.byKey(key), warnIfMissed: false);
    await tester.pump();

    expect(find.byKey(progress), findsOneWidget);
    expect(tester.getSize(find.byKey(key)), size);

    if (succeeds) {
      answer.complete(result);
    } else {
      answer.completeError(offline);
    }
    await tester.pumpAndSettle();

    expect(find.byKey(progress), findsNothing);
  }

  for (final succeeds in [true, false]) {
    final end = succeeds ? 'the Core answers' : 'the Core fails';

    testWidgets('the claim code button turns and asks once until $end', (
      tester,
    ) async {
      final answer = Completer<ClaimCodeResult>();
      Future<ClaimCodeResult> send() => notebookApi.createClaimCode(
        profileId: profile.id,
        opId: any(named: 'opId'),
      );
      when(send).thenAnswer((_) => answer.future);
      await open(tester);

      await waitFor(
        tester,
        key: ServantClaimCodeCardKeys.generateButton,
        progress: ServantClaimCodeCardKeys.progress,
        answer: answer,
        result: const ClaimCodeResult(code: '123456'),
        succeeds: succeeds,
      );

      expect(
        find.byKey(ServantClaimCodeCardKeys.code),
        succeeds ? findsOneWidget : findsNothing,
      );
      verify(send).called(1);
    });

    testWidgets('«اعرض كود جديد» turns and asks once until $end', (
      tester,
    ) async {
      final answer = Completer<ClaimCodeResult>();
      Future<ClaimCodeResult> send() => notebookApi.createClaimCode(
        profileId: profile.id,
        opId: any(named: 'opId'),
      );
      when(send).thenAnswer((_) async => const ClaimCodeResult(code: '123456'));
      await open(tester);
      await tester.tap(find.byKey(ServantClaimCodeCardKeys.generateButton));
      await tester.pumpAndSettle();
      when(send).thenAnswer((_) => answer.future);

      await waitFor(
        tester,
        key: ServantClaimCodeCardKeys.newCodeButton,
        progress: ServantClaimCodeCardKeys.progress,
        answer: answer,
        result: const ClaimCodeResult(code: '654321'),
        succeeds: succeeds,
      );

      expect(
        tester
            .widget<SelectableText>(
              find.descendant(
                of: find.byKey(ServantClaimCodeCardKeys.code),
                matching: find.byType(SelectableText),
              ),
            )
            .data,
        succeeds ? '654321' : '123456',
      );
      verify(send).called(2);
    });

    testWidgets('«عرض المزيد» turns and asks once until $end', (tester) async {
      final answer = Completer<InboxPage>();
      Future<InboxPage> send() =>
          notebookApi.getInbox(profile.id, cursor: 'two');
      when(send).thenAnswer((_) => answer.future);
      await open(tester);
      await show(tester, ServantInboxCardKeys.loadMoreButton);

      await waitFor(
        tester,
        key: ServantInboxCardKeys.loadMoreButton,
        progress: ServantInboxCardKeys.loadMoreProgress,
        answer: answer,
        // The same cursor again, so the button stays to be measured.
        result: const InboxPage(items: [], unreadCount: 1, nextCursor: 'two'),
        succeeds: succeeds,
      );

      expect(
        tester
            .widget<TextButton>(find.byKey(ServantInboxCardKeys.loadMoreButton))
            .enabled,
        isTrue,
      );
      verify(send).called(1);
    });

    testWidgets('an unread notification turns and is marked once until $end', (
      tester,
    ) async {
      final answer = Completer<InboxItem>();
      Future<InboxItem> send() => notebookApi.markInboxItemRead(
        profileId: profile.id,
        itemId: unread.id,
        opId: any(named: 'opId'),
      );
      when(send).thenAnswer((_) => answer.future);
      await open(tester);
      final item = ServantInboxCardKeys.itemFor(unread.id);
      await show(tester, item);

      await waitFor(
        tester,
        key: item,
        progress: ServantInboxCardKeys.progressFor(unread.id),
        answer: answer,
        result: InboxItem(
          id: unread.id,
          kind: unread.kind,
          title: unread.title,
          body: unread.body,
          data: const {},
          readAt: DateTime.utc(2026, 12, 9),
        ),
        succeeds: succeeds,
      );

      expect(
        tester
            .widget<Icon>(
              find.descendant(
                of: find.byKey(item),
                matching: find.byType(Icon),
              ),
            )
            .icon,
        succeeds ? Symbols.notifications : Symbols.notifications_active,
      );
      verify(send).called(1);
    });

    testWidgets('a notification switch turns and sends once until $end', (
      tester,
    ) async {
      final answer = Completer<List<NotificationPref>>();
      Future<List<NotificationPref>> send() =>
          notebookApi.updateNotificationPrefs(
            profileId: profile.id,
            opId: any(named: 'opId'),
            items: any(named: 'items'),
          );
      when(send).thenAnswer((_) => answer.future);
      await open(tester);
      final tile = ServantPrefsCardKeys.prefFor(pref.kind);
      await show(tester, tile);

      await waitFor(
        tester,
        key: tile,
        progress: ServantPrefsCardKeys.progressFor(pref.kind),
        answer: answer,
        result: const [NotificationPref(kind: 'medal', enabled: false)],
        succeeds: succeeds,
      );

      expect(tester.widget<SwitchListTile>(find.byKey(tile)).value, !succeeds);
      verify(send).called(1);
    });

    testWidgets('an item reminder switch turns and sends once until $end', (
      tester,
    ) async {
      final answer = Completer<List<ItemReminder>>();
      Future<List<ItemReminder>> send() => notebookApi.updateItemReminders(
        profileId: profile.id,
        opId: any(named: 'opId'),
        items: any(named: 'items'),
      );
      when(send).thenAnswer((_) => answer.future);
      await open(tester);
      final tile = ServantItemRemindersCardKeys.reminderFor(reminder.key);
      await show(tester, tile);

      await waitFor(
        tester,
        key: tile,
        progress: ServantItemRemindersCardKeys.progressFor(reminder.key),
        answer: answer,
        result: const [ItemReminder(key: 'bible', enabled: false)],
        succeeds: succeeds,
      );

      expect(tester.widget<SwitchListTile>(find.byKey(tile)).value, !succeeds);
      verify(send).called(1);
    });
  }
}
