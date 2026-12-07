import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// One offered item in the rule editor: on or off for the day, and its daily
/// target when it counts.
class ServantRuleItemTile extends StatelessWidget {
  final RuleItem offered;

  /// The item as the day holds it; null when the day does not have it.
  final RuleItem? selected;
  final bool isSaving;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<int> onTargetChanged;

  const ServantRuleItemTile({
    required this.offered,
    required this.isSaving,
    required this.onEnabledChanged,
    required this.onTargetChanged,
    this.selected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final active = selected;

    return Column(
      children: [
        SwitchListTile(
          key: ServantRuleItemTileKeys.toggleFor(offered.key),
          secondary: Icon(NotebookItemCatalog.iconFor(offered.key)),
          title: Text(NotebookItemCatalog.labelFor(offered.key)),
          value: active != null,
          onChanged: isSaving ? null : onEnabledChanged,
        ),
        if (active != null && !offered.isCheck)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 16,
              end: 8,
              bottom: 8,
            ),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    'الهدف اليومي',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                IconButton(
                  key: ServantRuleItemTileKeys.decrementTargetFor(offered.key),
                  tooltip: 'تقليل الهدف',
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  icon: const Icon(Symbols.remove),
                  onPressed: isSaving || active.target <= 1
                      ? null
                      : () => onTargetChanged(active.target - 1),
                ),
                Text(
                  active.target.inArabicDigits,
                  key: ServantRuleItemTileKeys.targetFor(offered.key),
                  style: textTheme.titleMedium,
                ),
                IconButton(
                  key: ServantRuleItemTileKeys.incrementTargetFor(offered.key),
                  tooltip: 'زيادة الهدف',
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  icon: const Icon(Symbols.add),
                  onPressed: isSaving
                      ? null
                      : () => onTargetChanged(active.target + 1),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

abstract final class ServantRuleItemTileKeys extends WidgetKeys {
  static Key toggleFor(String itemKey) =>
      ValueKey((ServantRuleItemTileKeys, #toggleFor, itemKey));
  static Key targetFor(String itemKey) =>
      ValueKey((ServantRuleItemTileKeys, #targetFor, itemKey));
  static Key decrementTargetFor(String itemKey) =>
      ValueKey((ServantRuleItemTileKeys, #decrementTargetFor, itemKey));
  static Key incrementTargetFor(String itemKey) =>
      ValueKey((ServantRuleItemTileKeys, #incrementTargetFor, itemKey));
}
