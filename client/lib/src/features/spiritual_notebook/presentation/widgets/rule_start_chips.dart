import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_choice_chip.dart';
import 'package:material_ui/material_ui.dart';

class RuleStartChips extends StatelessWidget {
  final CairoDay today;
  final CairoDay startsOn;

  /// The first day that may be chosen, where it is later than [today].
  final CairoDay? earliest;

  /// The last day that may be chosen, where one ends the choice.
  final CairoDay? latest;

  final ValueChanged<CairoDay>? onChosen;

  const RuleStartChips({
    required this.today,
    required this.startsOn,
    required this.onChosen,
    this.earliest,
    this.latest,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final onChosen = this.onChosen;
    final tomorrow = today.plusDays(1);
    final isOtherDay = startsOn != today && startsOn != tomorrow;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (key, label, day) in [
          (RuleStartChipsKeys.today, texts.notebook.day.today, today),
          (RuleStartChipsKeys.tomorrow, texts.notebook.day.tomorrow, tomorrow),
        ])
          NotebookChoiceChip(
            key: key,
            label: label,
            isSelected: startsOn == day,
            onSelected: onChosen == null || (earliest?.daysSince(day) ?? 0) > 0
                ? null
                : (_) => onChosen(day),
          ),
        NotebookChoiceChip(
          key: RuleStartChipsKeys.otherDay,
          label: isOtherDay
              ? startsOn.dayInWordsFrom(today)
              : texts.notebookRules.groupRuleEditor.otherDay,
          isSelected: isOtherDay,
          onSelected: onChosen == null
              ? null
              : (_) => unawaited(_pickDay(context, onChosen)),
        ),
      ],
    );
  }

  Future<void> _pickDay(
    BuildContext context,
    ValueChanged<CairoDay> onChosen,
  ) async {
    if (!context.isCurrentRoute) return;
    final day = await CairoDayPicker.show(
      context,
      first: earliest ?? today,
      initial: switch (latest) {
        final latest? when startsOn.daysSince(latest) > 0 => latest,
        _ => startsOn,
      },
      last: latest,
    );
    if (day != null) onChosen(day);
  }
}

abstract final class RuleStartChipsKeys extends WidgetKeys {
  static const Key today = ValueKey((RuleStartChipsKeys, #today));
  static const Key tomorrow = ValueKey((RuleStartChipsKeys, #tomorrow));
  static const Key otherDay = ValueKey((RuleStartChipsKeys, #otherDay));
}
