import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_account_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_reminder.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_account_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_claim_code_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_followers_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inbox_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_item_reminders_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_prefs_card.dart';
import 'package:material_ui/material_ui.dart';

class ServantAccountContent extends StatelessWidget {
  final CoreProfile profile;
  final bool showsWhoReadsAnswers;
  final ServantAccountLoaded state;
  final Future<void> Function() onRefresh;
  final VoidCallback onGenerateClaimCode;
  final ValueChanged<InboxItem> onInboxItemTap;
  final VoidCallback onLoadMoreInbox;
  final void Function(NotificationPref pref, bool enabled) onSetPrefEnabled;
  final void Function(ItemReminder reminder, bool enabled)
  onSetItemReminderEnabled;

  /// What is on its way for one inbox item or one setting.
  final Set<String> readingInboxIds;
  final Set<String> savingPrefKinds;
  final Set<String> savingReminderKeys;

  const ServantAccountContent({
    required this.profile,
    required this.showsWhoReadsAnswers,
    required this.state,
    required this.onRefresh,
    required this.onGenerateClaimCode,
    required this.onInboxItemTap,
    required this.onLoadMoreInbox,
    required this.onSetPrefEnabled,
    required this.onSetItemReminderEnabled,
    this.readingInboxIds = const {},
    this.savingPrefKinds = const {},
    this.savingReminderKeys = const {},
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookAccount;
    final sectionTitleStyle = TextTheme.of(
      context,
    ).titleMedium?.copyWith(fontWeight: FontWeight.w700);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 12,
          end: 16,
          bottom: 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            ServantAccountHeader(displayName: profile.displayName),
            ServantClaimCodeCard(
              claimCode: state.claimCode,
              isGenerating: state.isGeneratingClaimCode,
              onGenerate: onGenerateClaimCode,
            ),
            Text(texts.followers.title, style: sectionTitleStyle),
            ServantFollowersCard(
              followers: state.followers,
              showsWhoReadsAnswers: showsWhoReadsAnswers,
            ),
            Text(
              texts.inbox.title(count: state.inbox.unreadCount),
              style: sectionTitleStyle,
            ),
            ServantInboxCard(
              items: state.inbox.items,
              hasMore: state.hasMoreInbox,
              isLoadingMore: state.isLoadingMoreInbox,
              onItemTap: onInboxItemTap,
              onLoadMore: onLoadMoreInbox,
              readingIds: readingInboxIds,
            ),
            if (state.prefs.isNotEmpty)
              ServantPrefsCard(
                prefs: state.prefs,
                onSetPrefEnabled: onSetPrefEnabled,
                savingKinds: savingPrefKinds,
              ),
            if (state.itemReminders.isNotEmpty)
              ServantItemRemindersCard(
                itemReminders: state.itemReminders,
                onSetItemReminderEnabled: onSetItemReminderEnabled,
                savingKeys: savingReminderKeys,
              ),
          ],
        ),
      ),
    );
  }
}
