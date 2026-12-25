import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class WeekdayChips extends StatelessWidget {
  final Set<int> days;
  final ValueChanged<Set<int>> onChanged;
  final String? error;

  const WeekdayChips({
    required this.days,
    required this.onChanged,
    this.error,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text('الأيام', style: textTheme.titleSmall),
        Wrap(
          spacing: 6,
          children: [
            for (int day = 0; day < RuleWeek.daysPerWeek; day++)
              FilterChip(
                key: WeekdayChipsKeys.dayFor(day),
                label: Text(NotebookItemCatalog.shortWeekdayLabel(day)),
                selected: days.contains(day),
                onSelected: (isOn) =>
                    onChanged(isOn ? {...days, day} : days.difference({day})),
              ),
          ],
        ),
        Wrap(
          spacing: 6,
          children: [
            for (final set in WeekdaySet.values)
              ActionChip(
                key: switch (set) {
                  WeekdaySet.everyDay => WeekdayChipsKeys.everyDay,
                  WeekdaySet.workWeek => WeekdayChipsKeys.workWeek,
                  WeekdaySet.weekend => WeekdayChipsKeys.weekend,
                },
                label: Text(set.label),
                onPressed: () => onChanged(set.days),
              ),
          ],
        ),
        if (error case final error?)
          Text(
            error,
            key: WeekdayChipsKeys.error,
            style: textTheme.bodySmall?.copyWith(
              color: ColorScheme.of(context).error,
            ),
          ),
      ],
    );
  }
}

abstract final class WeekdayChipsKeys extends WidgetKeys {
  static const Key everyDay = ValueKey((WeekdayChipsKeys, #everyDay));
  static const Key workWeek = ValueKey((WeekdayChipsKeys, #workWeek));
  static const Key weekend = ValueKey((WeekdayChipsKeys, #weekend));
  static const Key error = ValueKey((WeekdayChipsKeys, #error));

  static Key dayFor(int weekday) =>
      ValueKey((WeekdayChipsKeys, #dayFor, weekday));
}
