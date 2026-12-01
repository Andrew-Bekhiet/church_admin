import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantAccountContent extends StatelessWidget {
  final CoreProfile profile;
  final ServantAccountState state;
  final Future<void> Function() onRefresh;
  final VoidCallback onGenerateClaimCode;
  final ValueChanged<InboxItem> onInboxItemTap;
  final VoidCallback onLoadMoreInbox;
  final void Function(NotificationPref pref, bool enabled) onTogglePref;
  final void Function(ItemReminder reminder, bool enabled) onToggleItemReminder;
  final VoidCallback? onOpenAdminFeatures;

  const ServantAccountContent({
    required this.profile,
    required this.state,
    required this.onRefresh,
    required this.onGenerateClaimCode,
    required this.onInboxItemTap,
    required this.onLoadMoreInbox,
    required this.onTogglePref,
    required this.onToggleItemReminder,
    this.onOpenAdminFeatures,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final sectionTitleStyle = textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final mutedStyle = textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final inboxItems = state.inbox?.items ?? const <InboxItem>[];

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
            Row(
              spacing: 12,
              children: [
                ExcludeSemantics(
                  child: CircleAvatar(
                    radius: 26,
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    child: Text(
                      profile.displayName.isEmpty
                          ? 'خ'
                          : profile.displayName.substring(0, 1),
                      style: textTheme.titleLarge,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.displayName,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text('حساب خادم في النوتة الروحية', style: mutedStyle),
                    ],
                  ),
                ),
              ],
            ),
            ServantClaimCodeCard(
              claimCode: state.claimCode,
              onGenerate: onGenerateClaimCode,
            ),
            if (onOpenAdminFeatures case final openAdmin?)
              Card.outlined(
                child: ListTile(
                  key: ServantAccountScreenKeys.adminFeaturesButton,
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    child: const Icon(Symbols.admin_panel_settings),
                  ),
                  title: const Text('إدارة ميزات النوتة'),
                  subtitle: const Text(
                    'فتح وقفل الميزات للكنيسة والمراحل والفصول',
                  ),
                  trailing: const Icon(Symbols.chevron_left),
                  onTap: openAdmin,
                ),
              ),
            Text('مين بيتابعني', style: sectionTitleStyle),
            Card.outlined(
              key: ServantAccountScreenKeys.followersSection,
              child: state.followers.isEmpty
                  ? Padding(
                      padding: const EdgeInsetsDirectional.all(14),
                      child: Text(
                        'مفيش حد بيتابع نوتتك حالياً.',
                        style: mutedStyle,
                      ),
                    )
                  : Column(
                      children: [
                        for (final (i, follower)
                            in state.followers.indexed) ...[
                          if (i > 0) const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Symbols.visibility),
                            title: Text(follower.name),
                            subtitle: Text(_roleLabel(follower.role)),
                          ),
                        ],
                      ],
                    ),
            ),
            Text(
              'الإشعارات (${state.inbox?.unreadCount ?? 0} غير مقروء)',
              style: sectionTitleStyle,
            ),
            Card.outlined(
              key: ServantAccountScreenKeys.inboxSection,
              child: inboxItems.isEmpty
                  ? Padding(
                      padding: const EdgeInsetsDirectional.all(14),
                      child: Text('مفيش إشعارات دلوقتي.', style: mutedStyle),
                    )
                  : Column(
                      children: [
                        for (final (i, item) in inboxItems.indexed) ...[
                          if (i > 0) const Divider(height: 1),
                          ListTile(
                            leading: Icon(
                              item.isRead
                                  ? Symbols.notifications
                                  : Symbols.notifications_active,
                              color: item.isRead
                                  ? colorScheme.onSurfaceVariant
                                  : colorScheme.primary,
                            ),
                            title: Text(item.title),
                            subtitle: Text(item.body),
                            onTap: () => onInboxItemTap(item),
                          ),
                        ],
                        if (state.hasMoreInbox) ...[
                          const Divider(height: 1),
                          TextButton(
                            key: ServantAccountScreenKeys.loadMoreInboxButton,
                            onPressed: state.isLoadingMoreInbox
                                ? null
                                : onLoadMoreInbox,
                            child: const Text('عرض المزيد'),
                          ),
                        ],
                      ],
                    ),
            ),
            if (state.prefs.isNotEmpty) ...[
              Text('إعدادات التنبيهات', style: sectionTitleStyle),
              Card.outlined(
                key: ServantAccountScreenKeys.prefsSection,
                child: Column(
                  children: [
                    for (final (i, pref) in state.prefs.indexed) ...[
                      if (i > 0) const Divider(height: 1),
                      SwitchListTile(
                        title: Text(pref.kind),
                        subtitle: pref.time != null
                            ? Text('الساعة ${pref.time}')
                            : null,
                        value: pref.enabled,
                        onChanged: (enabled) => onTogglePref(pref, enabled),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (state.itemReminders.isNotEmpty) ...[
              Text('تذكيرات البنود', style: sectionTitleStyle),
              Card.outlined(
                key: ServantAccountScreenKeys.itemRemindersSection,
                child: Column(
                  children: [
                    for (final (i, reminder)
                        in state.itemReminders.indexed) ...[
                      if (i > 0) const Divider(height: 1),
                      SwitchListTile(
                        title: Text(NotebookItemCatalog.labelFor(reminder.key)),
                        subtitle: switch (reminder.time) {
                          final time? => Text(time),
                          null => null,
                        },
                        value: reminder.enabled,
                        onChanged: (enabled) =>
                            onToggleItemReminder(reminder, enabled),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _roleLabel(String role) => switch (role) {
    'priest' => 'الأب الكاهن',
    'service_leader' => 'أمين الخدمة',
    _ => 'خادم',
  };
}
