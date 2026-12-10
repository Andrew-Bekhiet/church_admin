import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// The seven weekdays of a rule and, for the one picked, each item on or
/// off with its daily target. A person's rule and a class's or service's
/// rule both edit their days with it.
class RuleWeekdaysEditor extends StatelessWidget {
  static const int _daysPerWeek = 7;

  final int selectedWeekday;

  /// The items the picked day can have.
  final List<RuleItem> items;

  /// The items the picked day has, by key.
  final Map<String, RuleItem> dayItems;
  final bool isSaving;

  /// What shows when there is no item to switch on.
  final String emptyText;
  final ValueChanged<int> onWeekdaySelected;
  final void Function(RuleItem item, {required bool enabled})
  onItemEnabledChanged;
  final void Function(RuleItem item, int target) onTargetChanged;

  const RuleWeekdaysEditor({
    required this.selectedWeekday,
    required this.items,
    required this.dayItems,
    required this.isSaving,
    required this.emptyText,
    required this.onWeekdaySelected,
    required this.onItemEnabledChanged,
    required this.onTargetChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (int day = 0; day < _daysPerWeek; day++)
                ChoiceChip(
                  key: RuleWeekdaysEditorKeys.weekdayChipFor(day),
                  label: Text(NotebookItemCatalog.weekdayLabel(day)),
                  selected: selectedWeekday == day,
                  onSelected: (_) => onWeekdaySelected(day),
                ),
            ],
          ),
        ),
        // The light card: on the theme's tan card the target's label does
        // not read.
        Card.outlined(
          color: colorScheme.surfaceContainerLowest,
          child: items.isEmpty
              ? Padding(
                  padding: const EdgeInsetsDirectional.all(16),
                  child: Text(
                    emptyText,
                    key: RuleWeekdaysEditorKeys.empty,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (final (index, item) in items.indexed) ...[
                      if (index > 0) const Divider(height: 1),
                      ServantRuleItemTile(
                        offered: item,
                        selected: dayItems[item.key],
                        isSaving: isSaving,
                        onEnabledChanged: (enabled) =>
                            onItemEnabledChanged(item, enabled: enabled),
                        onTargetChanged: (target) =>
                            onTargetChanged(item, target),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

abstract final class RuleWeekdaysEditorKeys extends WidgetKeys {
  static const Key empty = ValueKey((RuleWeekdaysEditorKeys, #empty));

  static Key weekdayChipFor(int weekday) =>
      ValueKey((RuleWeekdaysEditorKeys, #weekdayChipFor, weekday));
}
