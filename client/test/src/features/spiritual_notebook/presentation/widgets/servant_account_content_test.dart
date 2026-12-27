import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_account_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/claim_code_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_reminder.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/follower_view_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notification_pref_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_account_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_claim_code_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_followers_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inbox_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_item_reminders_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_prefs_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const profile = CoreProfile(
    id: 'profile-1',
    displayName: 'مينا جرجس',
    role: CoreProfileRole.self,
    features: {CoreFeature.notebook},
    pinProtected: false,
  );
  const emptyInbox = InboxPage(items: [], unreadCount: 0);
  const inboxItem = InboxItem(
    id: 'inbox-1',
    kind: 'encouragement',
    title: 'تشجيع',
    body: 'ربنا يباركك',
    data: {},
  );

  Future<void> pumpContent(
    WidgetTester tester,
    ServantAccountLoaded state, {
    VoidCallback? onGenerateClaimCode,
    ValueChanged<InboxItem>? onInboxItemTap,
    VoidCallback? onLoadMoreInbox,
    void Function(NotificationPref pref, bool enabled)? onSetPrefEnabled,
    void Function(ItemReminder reminder, bool enabled)?
    onSetItemReminderEnabled,
    ThemeData? theme,
  }) => SpiritualNotebookTestApp.pump(
    tester,
    ServantAccountContent(
      profile: profile,
      state: state,
      showsWhoReadsAnswers: false,
      onRefresh: () async {},
      onGenerateClaimCode: onGenerateClaimCode ?? () {},
      onInboxItemTap: onInboxItemTap ?? (_) {},
      onLoadMoreInbox: onLoadMoreInbox ?? () {},
      onSetPrefEnabled: onSetPrefEnabled ?? (_, _) {},
      onSetItemReminderEnabled: onSetItemReminderEnabled ?? (_, _) {},
    ),
    theme: theme,
  );

  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );

  ServantAccountLoaded account({
    List<FollowerView> followers = const [],
    InboxPage inbox = emptyInbox,
    List<NotificationPref> prefs = const [],
    List<ItemReminder> itemReminders = const [],
    ClaimCodeResult? claimCode,
    bool isLoadingMoreInbox = false,
    bool isGeneratingClaimCode = false,
  }) => ServantAccountLoaded(
    followers: followers,
    inbox: inbox,
    prefs: prefs,
    itemReminders: itemReminders,
    claimCode: claimCode,
    isLoadingMoreInbox: isLoadingMoreInbox,
    isGeneratingClaimCode: isGeneratingClaimCode,
  );

  group('ServantAccountContent', () {
    testWidgets(
      'with nothing loaded the generate button asks for a claim code and the '
      'settings sections stay hidden',
      (tester) async {
        bool generateCalled = false;
        await pumpContent(
          tester,
          account(),
          onGenerateClaimCode: () => generateCalled = true,
        );

        expect(
          find.byKey(ServantPrefsCardKeys.self),
          findsNothing,
        );
        expect(
          find.byKey(ServantItemRemindersCardKeys.self),
          findsNothing,
        );

        await tester.tap(
          find.byKey(ServantClaimCodeCardKeys.generateButton),
        );
        expect(generateCalled, isTrue);
      },
    );

    testWidgets('the generate button waits while a code is on its way', (
      tester,
    ) async {
      bool generateCalled = false;
      await pumpContent(
        tester,
        account(isGeneratingClaimCode: true),
        onGenerateClaimCode: () => generateCalled = true,
      );

      await tester.tap(
        find.byKey(ServantClaimCodeCardKeys.generateButton),
        warnIfMissed: false,
      );
      expect(generateCalled, isFalse);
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
          account(claimCode: claimCode),
          onGenerateClaimCode: () => generateCalled = true,
        );

        final display = find.byKey(ServantClaimCodeCardKeys.code);
        expect(tester.getSemantics(display), isSemantics(isLiveRegion: true));
        expect(
          find.byKey(ServantClaimCodeCardKeys.copyButton),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantClaimCodeCardKeys.expiry),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(ServantClaimCodeCardKeys.newCodeButton),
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
          role: FollowerRole.priest,
          permissions: const [
            CoreServantPermission.view,
            CoreServantPermission.setRule,
          ],
          lastViewedAt: DateTime.utc(2026, 11, 30, 15, 24),
        );

        await pumpContent(tester, account(followers: [follower]));

        final subtitle = tester
            .widget<Text>(
              find.byKey(ServantFollowersCardKeys.followerDetailsFor(0)),
            )
            .data;
        expect(subtitle, contains('الأب الكاهن'));
        expect(subtitle, contains(follower.permissionsIn(t)));
        expect(subtitle, contains(follower.lastViewedIn(t)));
      },
    );

    testWidgets('tapping an inbox item and load more call their callbacks', (
      tester,
    ) async {
      InboxItem? tappedItem;
      bool loadMoreCalled = false;

      await pumpContent(
        tester,
        account(
          inbox: const InboxPage(
            items: [inboxItem],
            unreadCount: 1,
            nextCursor: 'cursor-2',
          ),
        ),
        onInboxItemTap: (item) => tappedItem = item,
        onLoadMoreInbox: () => loadMoreCalled = true,
      );

      await tester.tap(
        find.byKey(ServantInboxCardKeys.itemFor(inboxItem.id)),
      );
      final loadMore = find.byKey(ServantInboxCardKeys.loadMoreButton);
      await scrollTo(tester, loadMore);
      await tester.tap(loadMore);

      expect(tappedItem, inboxItem);
      expect(loadMoreCalled, isTrue);
    });

    testWidgets('load more waits while the next page is loading', (
      tester,
    ) async {
      bool loadMoreCalled = false;
      await pumpContent(
        tester,
        account(
          isLoadingMoreInbox: true,
          inbox: const InboxPage(
            items: [inboxItem],
            unreadCount: 1,
            nextCursor: 'cursor-2',
          ),
        ),
        onLoadMoreInbox: () => loadMoreCalled = true,
      );

      final loadMore = find.byKey(ServantInboxCardKeys.loadMoreButton);
      await scrollTo(tester, loadMore);
      await tester.tap(loadMore);
      expect(loadMoreCalled, isFalse);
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
          account(prefs: const [pref]),
          onSetPrefEnabled: (pref, enabled) => toggled = (pref, enabled),
        );

        final tileFinder = find.byKey(
          ServantPrefsCardKeys.prefFor(pref.kind),
        );
        await scrollTo(tester, tileFinder);
        final title = tester.widget<Text>(
          find.byKey(ServantPrefsCardKeys.titleFor(pref.kind)),
        );
        expect(title.data, pref.labelIn(t));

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
          account(itemReminders: const [reminder]),
          onSetItemReminderEnabled: (reminder, enabled) =>
              toggled = (reminder, enabled),
        );

        final tileFinder = find.byKey(
          ServantItemRemindersCardKeys.reminderFor(reminder.key),
        );
        await scrollTo(tester, tileFinder);
        await tester.tap(tileFinder);

        expect(toggled, (reminder, !reminder.enabled));
      },
    );

    testWidgets('every card of «حسابي» is the same light card', (tester) async {
      final theme = NotebookContrast.appTheme(dark: false);
      await pumpContent(
        tester,
        account(
          prefs: const [NotificationPref(kind: 'tree_reminder', enabled: true)],
          itemReminders: const [
            ItemReminder(key: 'prayer_prime', enabled: false),
          ],
        ),
        theme: theme,
      );

      final cards = tester.widgetList<Card>(
        find.descendant(
          of: find.byType(ServantAccountContent),
          matching: find.byType(Card),
          skipOffstage: false,
        ),
      );
      expect(cards, hasLength(5));
      expect(
        cards.map((card) => card.color),
        everyElement(theme.colorScheme.surfaceContainerLowest),
      );
    });

    for (final dark in [false, true]) {
      testWidgets(
        'every switch shows on its card whether on or off '
        '(${dark ? 'dark' : 'light'})',
        (tester) async {
          const pref = NotificationPref(kind: 'tree_reminder', enabled: true);
          const reminder = ItemReminder(key: 'prayer_prime', enabled: false);
          await pumpContent(
            tester,
            account(prefs: const [pref], itemReminders: const [reminder]),
            theme: NotebookContrast.appTheme(dark: dark),
          );

          for (final tile in [
            find.byKey(ServantPrefsCardKeys.prefFor(pref.kind)),
            find.byKey(ServantItemRemindersCardKeys.reminderFor(reminder.key)),
          ]) {
            await scrollTo(tester, tile);
            final card = NotebookContrast.surfaceUnder(tester, tile);
            final (:onTrack, :offOutline) = NotebookContrast.switchColorsOf(
              tester,
              tile,
            );
            expect(
              onTrack.contrastAgainst(card),
              greaterThanOrEqualTo(NotebookContrast.forGraphics),
            );
            expect(
              offOutline.contrastAgainst(card),
              greaterThanOrEqualTo(NotebookContrast.forGraphics),
            );
          }
        },
      );
    }
  });
}
