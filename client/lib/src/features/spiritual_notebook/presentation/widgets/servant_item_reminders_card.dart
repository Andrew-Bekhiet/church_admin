import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// A reminder per notebook item, each with a switch.
class ServantItemRemindersCard extends StatelessWidget {
  final List<ItemReminder> itemReminders;
  final void Function(ItemReminder reminder, bool enabled)
  onSetItemReminderEnabled;

  const ServantItemRemindersCard({
    required this.itemReminders,
    required this.onSetItemReminderEnabled,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          'تذكيرات البنود',
          style: TextTheme.of(
            context,
          ).titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        // The theme paints cards in primary's tan, where a switch that is
        // on loses its track: the light card shows the theme's switch.
        Card.outlined(
          key: ServantItemRemindersCardKeys.self,
          color: ColorScheme.of(context).surfaceContainerLowest,
          child: Column(
            children: [
              for (final (i, reminder) in itemReminders.indexed) ...[
                if (i > 0) const Divider(height: 1),
                SwitchListTile(
                  key: ServantItemRemindersCardKeys.reminderFor(reminder.key),
                  title: Text(NotebookItemCatalog.labelFor(reminder.key)),
                  subtitle: switch (reminder.effectiveTime) {
                    final time? => Text('الساعة ${time.withArabicDigits}'),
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
    );
  }
}

abstract final class ServantItemRemindersCardKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantItemRemindersCardKeys, #self));

  static Key reminderFor(String itemKey) =>
      ValueKey((ServantItemRemindersCardKeys, #reminderFor, itemKey));
}
