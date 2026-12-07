import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/pump_spiritual_notebook.dart';

void main() {
  const profile = CoreProfile(
    id: 'profile-1',
    displayName: 'مينا جرجس',
    role: 'self',
    features: {'notebook'},
    pinProtected: false,
  );
  const inboxItem = InboxItem(
    id: 'inbox-1',
    kind: 'encouragement',
    title: 'تشجيع',
    body: 'ربنا يباركك',
    data: {},
  );

  Future<void> pumpContent(
    WidgetTester tester,
    ServantAccountState state, {
    VoidCallback? onGenerateClaimCode,
    ValueChanged<InboxItem>? onInboxItemTap,
    VoidCallback? onLoadMoreInbox,
    void Function(NotificationPref pref, bool enabled)? onTogglePref,
    void Function(ItemReminder reminder, bool enabled)? onToggleItemReminder,
  }) => pumpSpiritualNotebookApp(
    tester,
    ServantAccountContent(
      profile: profile,
      state: state,
      onRefresh: () async {},
      onGenerateClaimCode: onGenerateClaimCode ?? () {},
      onInboxItemTap: onInboxItemTap ?? (_) {},
      onLoadMoreInbox: onLoadMoreInbox ?? () {},
      onTogglePref: onTogglePref ?? (_, _) {},
      onToggleItemReminder: onToggleItemReminder ?? (_, _) {},
    ),
  );

  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );

  group('ServantAccountContent', () {
    testWidgets(
      'with nothing loaded the generate button asks for a claim code and the '
      'settings sections stay hidden',
      (tester) async {
        bool generateCalled = false;
        await pumpContent(
          tester,
          const ServantAccountState(),
          onGenerateClaimCode: () => generateCalled = true,
        );

        expect(
          find.byKey(ServantAccountScreenKeys.prefsSection),
          findsNothing,
        );
        expect(
          find.byKey(ServantAccountScreenKeys.itemRemindersSection),
          findsNothing,
        );

        await tester.tap(
          find.byKey(ServantAccountScreenKeys.generateClaimCodeButton),
        );
        expect(generateCalled, isTrue);
      },
    );

    testWidgets('the generate button waits while a code is on its way', (
      tester,
    ) async {
      await pumpContent(
        tester,
        const ServantAccountState(isGeneratingClaimCode: true),
      );

      final button = tester.widget<FilledButton>(
        find.byKey(ServantAccountScreenKeys.generateClaimCodeButton),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets(
      'a claim code is announced, can be copied, shows until when it works, '
      'and a new one can be asked for',
      (tester) async {
        final handle = tester.ensureSemantics();
        bool generateCalled = false;
        final claimCode = ClaimCodeResult(
          code: 'ABCD-1234',
          expiresAt: DateTime.utc(2026, 12, 1, 9, 10),
        );

        await pumpContent(
          tester,
          ServantAccountState(claimCode: claimCode),
          onGenerateClaimCode: () => generateCalled = true,
        );

        final display = find.byKey(ServantAccountScreenKeys.claimCodeDisplay);
        expect(tester.getSemantics(display), isSemantics(isLiveRegion: true));
        expect(
          find.byKey(ServantAccountScreenKeys.copyClaimCodeButton),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantAccountScreenKeys.claimCodeExpiry),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(ServantAccountScreenKeys.newClaimCodeButton),
        );
        expect(generateCalled, isTrue);

        handle.dispose();
      },
    );

    testWidgets(
      'a follower shows his role, what he may do, and when he last looked',
      (tester) async {
        final follower = FollowerView(
          name: 'أبونا يوحنا',
          role: 'priest',
          permissions: const ['view', 'set_rule'],
          lastViewedAt: DateTime.utc(2026, 11, 30, 15, 24),
        );

        await pumpContent(tester, ServantAccountState(followers: [follower]));

        final tile = tester.widget<ListTile>(
          find.byKey(ServantAccountScreenKeys.followerFor(0)),
        );
        final subtitle = (tile.subtitle as Text?)?.data;
        expect(subtitle, contains(follower.roleLabel));
        expect(subtitle, contains(follower.permissionsLabel));
        expect(subtitle, contains(follower.lastViewedLabel));
      },
    );

    testWidgets('tapping an inbox item and load more call their callbacks', (
      tester,
    ) async {
      InboxItem? tappedItem;
      bool loadMoreCalled = false;

      await pumpContent(
        tester,
        const ServantAccountState(
          inbox: InboxPage(
            items: [inboxItem],
            unreadCount: 1,
            nextCursor: 'cursor-2',
          ),
        ),
        onInboxItemTap: (item) => tappedItem = item,
        onLoadMoreInbox: () => loadMoreCalled = true,
      );

      await tester.tap(
        find.descendant(
          of: find.byKey(ServantAccountScreenKeys.inboxSection),
          matching: find.byType(ListTile),
        ),
      );
      final loadMore = find.byKey(ServantAccountScreenKeys.loadMoreInboxButton);
      await scrollTo(tester, loadMore);
      await tester.tap(loadMore);

      expect(tappedItem, inboxItem);
      expect(loadMoreCalled, isTrue);
    });

    testWidgets('load more waits while the next page is loading', (
      tester,
    ) async {
      await pumpContent(
        tester,
        const ServantAccountState(
          isLoadingMoreInbox: true,
          inbox: InboxPage(
            items: [inboxItem],
            unreadCount: 1,
            nextCursor: 'cursor-2',
          ),
        ),
      );

      final loadMore = find.byKey(ServantAccountScreenKeys.loadMoreInboxButton);
      await scrollTo(tester, loadMore);
      expect(tester.widget<TextButton>(loadMore).onPressed, isNull);
    });

    testWidgets(
      'a notification kind is named in Arabic and switching it sends the '
      'opposite value',
      (tester) async {
        const pref = NotificationPref(
          kind: 'tree_reminder',
          enabled: true,
          time: '20:00',
        );
        (NotificationPref, bool)? toggled;

        await pumpContent(
          tester,
          const ServantAccountState(prefs: [pref]),
          onTogglePref: (pref, enabled) => toggled = (pref, enabled),
        );

        final tileFinder = find.byKey(
          ServantAccountScreenKeys.prefFor(pref.kind),
        );
        await scrollTo(tester, tileFinder);
        final title = tester.widget<SwitchListTile>(tileFinder).title as Text?;
        expect(title?.data, pref.label);

        await tester.tap(tileFinder);
        expect(toggled, (pref, !pref.enabled));
      },
    );

    testWidgets(
      'switching an item reminder sends the opposite value',
      (tester) async {
        const reminder = ItemReminder(
          key: 'prayer_prime',
          enabled: false,
          defaultTime: '07:00',
        );
        (ItemReminder, bool)? toggled;

        await pumpContent(
          tester,
          const ServantAccountState(itemReminders: [reminder]),
          onToggleItemReminder: (reminder, enabled) =>
              toggled = (reminder, enabled),
        );

        final tileFinder = find.byKey(
          ServantAccountScreenKeys.itemReminderFor(reminder.key),
        );
        await scrollTo(tester, tileFinder);
        await tester.tap(tileFinder);

        expect(toggled, (reminder, !reminder.enabled));
      },
    );
  });
}
