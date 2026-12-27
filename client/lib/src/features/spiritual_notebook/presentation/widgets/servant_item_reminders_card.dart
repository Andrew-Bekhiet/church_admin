import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits_in_text.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_reminder.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_setting_tile.dart';
import 'package:material_ui/material_ui.dart';

/// A reminder per notebook item, each with a switch.
class ServantItemRemindersCard extends StatelessWidget {
  final List<ItemReminder> itemReminders;
  final void Function(ItemReminder reminder, bool enabled)
  onSetItemReminderEnabled;

  /// The items whose reminder is being switched.
  final Set<String> savingKeys;

  const ServantItemRemindersCard({
    required this.itemReminders,
    required this.onSetItemReminderEnabled,
    this.savingKeys = const {},
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          texts.notebookAccount.itemReminders.title,
          style: TextTheme.of(
            context,
          ).titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        // The theme paints cards in primary's tan, where a switch that is
        // on loses its track: «حسابي» draws all its cards light.
        Card.outlined(
          key: ServantItemRemindersCardKeys.self,
          color: ColorScheme.of(context).surfaceContainerLowest,
          child: Column(
            children: [
              for (final (i, reminder) in itemReminders.indexed) ...[
                if (i > 0) const Divider(height: 1),
                ServantSettingTile(
                  tileKey: ServantItemRemindersCardKeys.reminderFor(
                    reminder.key,
                  ),
                  progressKey: ServantItemRemindersCardKeys.progressFor(
                    reminder.key,
                  ),
                  isSaving: savingKeys.contains(reminder.key),
                  title: Text(
                    reminder.name ??
                        NotebookItemCatalog.labelFor(
                          texts,
                          reminder.key,
                        ),
                    key: ServantItemRemindersCardKeys.nameFor(reminder.key),
                  ),
                  subtitle: switch (reminder.effectiveTime) {
                    final time? => Text(
                      texts.notebookAccount.notifications.time(
                        time: time.asArabicTime,
                      ),
                    ),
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

  static Key nameFor(String itemKey) =>
      ValueKey((ServantItemRemindersCardKeys, #nameFor, itemKey));

  static Key progressFor(String itemKey) =>
      ValueKey((ServantItemRemindersCardKeys, #progressFor, itemKey));

  static Key reminderFor(String itemKey) =>
      ValueKey((ServantItemRemindersCardKeys, #reminderFor, itemKey));
}
