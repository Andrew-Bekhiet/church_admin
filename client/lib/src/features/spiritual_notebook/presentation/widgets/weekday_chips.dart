import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/announced_error_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_choice_chip.dart';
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
    final texts = Translations.of(context);

    final textTheme = TextTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          texts.notebook.weekdaysTitle,
          style: textTheme.titleSmall,
        ),
        Wrap(
          spacing: 6,
          children: [
            for (final day in CoreWeekday.values)
              NotebookChoiceChip(
                key: WeekdayChipsKeys.dayFor(day),
                label: texts.notebook.weekdayShort(weekday: day),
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
                label: Text(
                  texts.notebook.weekdays(weekdays: set),
                ),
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
