import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class WeekdayChips extends StatelessWidget {
  final Set<CoreWeekday> days;
  final ValueChanged<Set<CoreWeekday>> onChanged;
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
            for (final day in CoreWeekday.values)
              NotebookChoiceChip(
                key: WeekdayChipsKeys.dayFor(day),
                label: day.shortLabel,
                isSelected: days.contains(day),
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
                key: WeekdayChipsKeys.setFor(set),
                label: Text(set.label),
                onPressed: () => onChanged(set.days),
              ),
          ],
        ),
        if (error case final error?)
          AnnouncedErrorText(error, textKey: WeekdayChipsKeys.error),
      ],
    );
  }
}

abstract final class WeekdayChipsKeys extends WidgetKeys {
  static const Key error = ValueKey((WeekdayChipsKeys, #error));

  static Key dayFor(CoreWeekday weekday) =>
      ValueKey((WeekdayChipsKeys, #dayFor, weekday));
  static Key setFor(WeekdaySet set) =>
      ValueKey((WeekdayChipsKeys, #setFor, set));
}
