import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// The whole week or one of its days, over a rule that is read.
class RuleDayStrip extends StatelessWidget {
  /// Null is the whole week.
  final int? selected;
  final ValueChanged<int?> onSelected;

  const RuleDayStrip({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = SpiritualNotebookColors.of(context);
    final labelStyle = TextTheme.of(context).titleMedium;
    final onPage = ColorScheme.of(context).onSurface;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 6,
        children: [
          for (final (key, label, day) in [
            (RuleDayStripKeys.all, 'الكل', null),
            for (int day = 0; day < RuleWeek.daysPerWeek; day++)
              (
                RuleDayStripKeys.dayFor(day),
                NotebookItemCatalog.shortWeekdayLabel(day),
                day,
              ),
          ])
            ChoiceChip(
              key: key,
              label: Text(label),
              selected: selected == day,
              color: selected == day
                  ? WidgetStatePropertyAll(colors.warning)
                  : null,
              labelStyle: labelStyle?.copyWith(
                color: selected == day ? colors.onWarning : onPage,
              ),
              checkmarkColor: colors.onWarning,
              onSelected: (_) => onSelected(day),
            ),
        ],
      ),
    );
  }
}

abstract final class RuleDayStripKeys extends WidgetKeys {
  static const Key all = ValueKey((RuleDayStripKeys, #all));

  static Key dayFor(int weekday) =>
      ValueKey((RuleDayStripKeys, #dayFor, weekday));
}
