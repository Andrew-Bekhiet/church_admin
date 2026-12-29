import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_choice_chip.dart';
import 'package:material_ui/material_ui.dart';

/// The whole week or one of its days, over a rule that is read.
class RuleDayStrip extends StatelessWidget {
  /// Null is the whole week.
  final CoreWeekday? selected;
  final ValueChanged<CoreWeekday?> onSelected;

  const RuleDayStrip({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 6,
        children: [
          for (final (key, label, day) in [
            (
              RuleDayStripKeys.all,
              texts.notebook.all,
              null,
            ),
            for (final day in CoreWeekday.values)
              (
                RuleDayStripKeys.dayFor(day),
                texts.notebook.weekdayShort(weekday: day),
                day,
              ),
          ])
            NotebookChoiceChip(
              key: key,
              label: label,
              isSelected: selected == day,
              onSelected: (_) => onSelected(day),
            ),
        ],
      ),
    );
  }
}

abstract final class RuleDayStripKeys extends WidgetKeys {
  static const Key all = ValueKey((RuleDayStripKeys, #all));

  static Key dayFor(CoreWeekday weekday) =>
      ValueKey((RuleDayStripKeys, #dayFor, weekday));
}
