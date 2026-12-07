import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's notification kinds and item reminders, each with a switch.
class ServantNotificationSettings extends StatelessWidget {
  final List<NotificationPref> prefs;
  final List<ItemReminder> itemReminders;
  final void Function(NotificationPref pref, bool enabled) onSetPrefEnabled;
  final void Function(ItemReminder reminder, bool enabled)
  onSetItemReminderEnabled;

  const ServantNotificationSettings({
    required this.prefs,
    required this.itemReminders,
    required this.onSetPrefEnabled,
    required this.onSetItemReminderEnabled,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final sectionTitleStyle = TextTheme.of(
      context,
    ).titleMedium?.copyWith(fontWeight: FontWeight.w700);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (prefs.isNotEmpty) ...[
          Text('إعدادات التنبيهات', style: sectionTitleStyle),
          Card.outlined(
            key: ServantAccountScreenKeys.prefsSection,
            child: Column(
              children: [
                for (final (i, pref) in prefs.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  SwitchListTile(
                    key: ServantAccountScreenKeys.prefFor(pref.kind),
                    title: Text(
                      pref.label,
                      key: ServantAccountScreenKeys.prefTitleFor(pref.kind),
                    ),
                    subtitle: pref.time != null
                        ? Text('الساعة ${pref.time}')
                        : null,
                    value: pref.enabled,
                    onChanged: (enabled) => onSetPrefEnabled(pref, enabled),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (itemReminders.isNotEmpty) ...[
          Text('تذكيرات البنود', style: sectionTitleStyle),
          Card.outlined(
            key: ServantAccountScreenKeys.itemRemindersSection,
            child: Column(
              children: [
                for (final (i, reminder) in itemReminders.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  SwitchListTile(
                    key: ServantAccountScreenKeys.itemReminderFor(reminder.key),
                    title: Text(NotebookItemCatalog.labelFor(reminder.key)),
                    subtitle: switch (reminder.effectiveTime) {
                      final time? => Text('الساعة $time'),
                      null => null,
                    },
                    value: reminder.enabled,
                    onChanged: (enabled) =>
                        onSetItemReminderEnabled(reminder, enabled),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
