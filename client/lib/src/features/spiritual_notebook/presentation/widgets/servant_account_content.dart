import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantAccountContent extends StatelessWidget {
  final CoreProfile profile;
  final ServantAccountState state;
  final Future<void> Function() onRefresh;
  final VoidCallback onGenerateClaimCode;
  final ValueChanged<InboxItem> onInboxItemTap;
  final void Function(NotificationPref pref, bool enabled) onTogglePref;

  const ServantAccountContent({
    required this.profile,
    required this.state,
    required this.onRefresh,
    required this.onGenerateClaimCode,
    required this.onInboxItemTap,
    required this.onTogglePref,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final inboxItems = state.inbox?.items ?? const <InboxItem>[];
    final visibleInbox = inboxItems.take(10).toList();

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 12,
          end: 16,
          bottom: 24,
        ),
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
                    Text(
                      'حساب خادم في النوتة الروحية',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ServantClaimCodeCard(
            claimCode: state.claimCode,
            onGenerate: onGenerateClaimCode,
          ),
          const SizedBox(height: 16),
          Text(
            'مين بيتابعني',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card.outlined(
            key: ServantAccountScreenKeys.followersSection,
            child: state.followers.isEmpty
                ? Padding(
                    padding: const EdgeInsetsDirectional.all(14),
                    child: Text(
                      'مفيش حد بيتابع نوتتك حالياً.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (int i = 0; i < state.followers.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Symbols.visibility),
                          title: Text(state.followers[i].name),
                          subtitle: Text(_roleLabel(state.followers[i].role)),
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            'الإشعارات (${state.inbox?.unreadCount ?? 0} غير مقروء)',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card.outlined(
            key: ServantAccountScreenKeys.inboxSection,
            child: visibleInbox.isEmpty
                ? Padding(
                    padding: const EdgeInsetsDirectional.all(14),
                    child: Text(
                      'مفيش إشعارات دلوقتي.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (int i = 0; i < visibleInbox.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            visibleInbox[i].isRead
                                ? Symbols.notifications
                                : Symbols.notifications_active,
                            color: visibleInbox[i].isRead
                                ? colorScheme.onSurfaceVariant
                                : colorScheme.primary,
                          ),
                          title: Text(visibleInbox[i].title),
                          subtitle: Text(visibleInbox[i].body),
                          onTap: () => onInboxItemTap(visibleInbox[i]),
                        ),
                      ],
                    ],
                  ),
          ),
          if (state.prefs.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'إعدادات التنبيهات',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Card.outlined(
              key: ServantAccountScreenKeys.prefsSection,
              child: Column(
                children: [
                  for (int i = 0; i < state.prefs.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    SwitchListTile(
                      title: Text(state.prefs[i].kind),
                      subtitle: state.prefs[i].time != null
                          ? Text('الساعة ${state.prefs[i].time}')
                          : null,
                      value: state.prefs[i].enabled,
                      onChanged: (enabled) =>
                          onTogglePref(state.prefs[i], enabled),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _roleLabel(String role) => switch (role) {
    'priest' => 'الأب الكاهن',
    'service_leader' => 'أمين الخدمة',
    _ => 'خادم',
  };
}
