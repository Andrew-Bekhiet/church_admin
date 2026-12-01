import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/pump_spiritual_notebook.dart';

void main() {
  const profile = CoreProfile(
    id: 'profile-1',
    displayName: 'مينا جرجس',
    role: 'servant',
    features: {'notebook'},
    pinProtected: false,
  );
  const follower = FollowerView(
    name: 'أبونا يوحنا',
    role: 'priest',
    permissions: ['view'],
  );
  const inboxItem = InboxItem(
    id: 'inbox-1',
    kind: 'follow_up',
    title: 'تنبيه متابعة',
    body: 'محتاج تفتقد مخدوم في فصلك',
    data: {},
  );
  const notificationPref = NotificationPref(
    kind: 'daily_reminder',
    enabled: true,
    time: '20:00',
  );
  const itemReminder = ItemReminder(
    key: 'prayer_prime',
    enabled: false,
    time: '07:00',
  );

  group('ServantAccountContent', () {
    testWidgets(
      'shows profile name, empty placeholders, and invokes onGenerateClaimCode '
      'when generate button is tapped',
      (tester) async {
        bool generateCalled = false;

        await pumpSpiritualNotebookApp(
          tester,
          ServantAccountContent(
            profile: profile,
            state: const ServantAccountState(),
            onRefresh: () async {},
            onGenerateClaimCode: () => generateCalled = true,
            onInboxItemTap: (_) {},
            onLoadMoreInbox: () {},
            onTogglePref: (_, _) {},
            onToggleItemReminder: (_, _) {},
          ),
        );

        expect(find.text(profile.displayName), findsOneWidget);
        expect(
          find.byKey(ServantAccountScreenKeys.generateClaimCodeButton),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(ServantAccountScreenKeys.followersSection),
            matching: find.text('مفيش حد بيتابع نوتتك حالياً.'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(ServantAccountScreenKeys.inboxSection),
            matching: find.text('مفيش إشعارات دلوقتي.'),
          ),
          findsOneWidget,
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
        await tester.pump();

        expect(generateCalled, isTrue);
      },
    );

    testWidgets(
      'displays live-region claim code and copy button when claimCode is set',
      (tester) async {
        final handle = tester.ensureSemantics();
        const claimCode = ClaimCodeResult(code: 'ABCD-1234');

        await pumpSpiritualNotebookApp(
          tester,
          ServantAccountContent(
            profile: profile,
            state: const ServantAccountState(claimCode: claimCode),
            onRefresh: () async {},
            onGenerateClaimCode: () {},
            onInboxItemTap: (_) {},
            onLoadMoreInbox: () {},
            onTogglePref: (_, _) {},
            onToggleItemReminder: (_, _) {},
          ),
        );

        final claimDisplayFinder = find.byKey(
          ServantAccountScreenKeys.claimCodeDisplay,
        );
        expect(claimDisplayFinder, findsOneWidget);
        expect(find.text(claimCode.code), findsOneWidget);
        expect(
          find.byKey(ServantAccountScreenKeys.copyClaimCodeButton),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantAccountScreenKeys.generateClaimCodeButton),
          findsNothing,
        );
        expect(
          tester.getSemantics(claimDisplayFinder),
          isSemantics(isLiveRegion: true),
        );

        handle.dispose();
      },
    );

    testWidgets(
      'shows followers, inbox items, and enabled load-more button and invokes '
      'inbox callbacks on tap',
      (tester) async {
        InboxItem? tappedItem;
        bool loadMoreCalled = false;

        await pumpSpiritualNotebookApp(
          tester,
          ServantAccountContent(
            profile: profile,
            state: const ServantAccountState(
              followers: [follower],
              inbox: InboxPage(
                items: [inboxItem],
                unreadCount: 1,
                nextCursor: 'cursor-2',
              ),
            ),
            onRefresh: () async {},
            onGenerateClaimCode: () {},
            onInboxItemTap: (item) => tappedItem = item,
            onLoadMoreInbox: () => loadMoreCalled = true,
            onTogglePref: (_, _) {},
            onToggleItemReminder: (_, _) {},
          ),
        );

        expect(
          find.descendant(
            of: find.byKey(ServantAccountScreenKeys.followersSection),
            matching: find.text(follower.name),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(ServantAccountScreenKeys.followersSection),
            matching: find.text('الأب الكاهن'),
          ),
          findsOneWidget,
        );

        final inboxTileFinder = find.descendant(
          of: find.byKey(ServantAccountScreenKeys.inboxSection),
          matching: find.byType(ListTile),
        );
        expect(inboxTileFinder, findsOneWidget);
        expect(find.text(inboxItem.title), findsOneWidget);
        expect(find.text(inboxItem.body), findsOneWidget);

        await tester.tap(inboxTileFinder);
        await tester.pump();
        expect(tappedItem, inboxItem);

        final loadMoreFinder = find.byKey(
          ServantAccountScreenKeys.loadMoreInboxButton,
        );
        await tester.scrollUntilVisible(
          loadMoreFinder,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        final loadMoreButton = tester.widget<TextButton>(loadMoreFinder);
        expect(loadMoreButton.onPressed, isNotNull);

        await tester.tap(loadMoreFinder);
        await tester.pump();
        expect(loadMoreCalled, isTrue);
      },
    );

    testWidgets(
      'disables load-more inbox button while isLoadingMoreInbox is true',
      (tester) async {
        await pumpSpiritualNotebookApp(
          tester,
          ServantAccountContent(
            profile: profile,
            state: const ServantAccountState(
              isLoadingMoreInbox: true,
              inbox: InboxPage(
                items: [inboxItem],
                unreadCount: 1,
                nextCursor: 'cursor-2',
              ),
            ),
            onRefresh: () async {},
            onGenerateClaimCode: () {},
            onInboxItemTap: (_) {},
            onLoadMoreInbox: () {},
            onTogglePref: (_, _) {},
            onToggleItemReminder: (_, _) {},
          ),
        );

        final loadMoreFinder = find.byKey(
          ServantAccountScreenKeys.loadMoreInboxButton,
        );
        await tester.scrollUntilVisible(
          loadMoreFinder,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        final loadMoreButton = tester.widget<TextButton>(loadMoreFinder);
        expect(loadMoreButton.onPressed, isNull);
      },
    );

    testWidgets(
      'shows notification prefs and item reminders sections and invokes toggle '
      'callbacks when switched',
      (tester) async {
        (NotificationPref, bool)? toggledPref;
        (ItemReminder, bool)? toggledReminder;

        await pumpSpiritualNotebookApp(
          tester,
          ServantAccountContent(
            profile: profile,
            state: const ServantAccountState(
              prefs: [notificationPref],
              itemReminders: [itemReminder],
            ),
            onRefresh: () async {},
            onGenerateClaimCode: () {},
            onInboxItemTap: (_) {},
            onLoadMoreInbox: () {},
            onTogglePref: (pref, enabled) => toggledPref = (pref, enabled),
            onToggleItemReminder: (reminder, enabled) =>
                toggledReminder = (reminder, enabled),
          ),
        );

        final prefsSectionFinder = find.byKey(
          ServantAccountScreenKeys.prefsSection,
        );
        await tester.scrollUntilVisible(
          prefsSectionFinder,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(prefsSectionFinder, findsOneWidget);

        final prefSwitchFinder = find.descendant(
          of: prefsSectionFinder,
          matching: find.byType(SwitchListTile),
        );
        await tester.tap(prefSwitchFinder);
        await tester.pump();
        expect(toggledPref, (notificationPref, false));

        final remindersSectionFinder = find.byKey(
          ServantAccountScreenKeys.itemRemindersSection,
        );
        await tester.scrollUntilVisible(
          remindersSectionFinder,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(remindersSectionFinder, findsOneWidget);

        final reminderSwitchFinder = find.descendant(
          of: remindersSectionFinder,
          matching: find.byType(SwitchListTile),
        );
        await tester.tap(reminderSwitchFinder);
        await tester.pump();
        expect(toggledReminder, (itemReminder, true));
      },
    );
  });
}
