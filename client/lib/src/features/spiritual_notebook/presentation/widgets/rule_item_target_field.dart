import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/rule_item_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_by_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_error_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_stepper.dart';
import 'package:material_ui/material_ui.dart';

class RuleItemTargetField extends StatelessWidget {
  final RuleItemFormController form;

  const RuleItemTargetField({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);
    final entry = form.entry;
    final item = entry.item;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        ListenableBuilder(
          listenable: form.target,
          builder: (_, _) => NotebookStepper(
            crossAxisAlignment: CrossAxisAlignment.start,
            decrementKey: RuleItemTargetFieldKeys.decrement,
            incrementKey: RuleItemTargetFieldKeys.increment,
            decrementTooltip: texts.notebookRules.targetStepper.decrease,
            incrementTooltip: texts.notebookRules.targetStepper.increase,
            onDecrement: form.canStepTarget(-1)
                ? () => form.stepTarget(-1)
                : null,
            onIncrement: form.canStepTarget(1)
                ? () => form.stepTarget(1)
                : null,
            child: Expanded(
              child: AdvancedTextInput<RuleItemError>(
                key: RuleItemTargetFieldKeys.target,
                field: form.target,
                translateError: (error) => error.messageIn(texts, item),
                labelText: item.reading == null
                    ? texts.notebookRules.targetStepper.dailyTarget
                    : texts.notebookRules.targetStepper.chaptersPerDay,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                errorMaxLines: 3,
              ),
            ),
          ),
        ),
        if (entry.lastHeld case final from? when from.commonTarget == null) ...[
          Text(
            texts.notebookRules.item.targetDiffers,
            key: RuleItemTargetFieldKeys.differsByDay,
            style: textTheme.bodySmall,
          ),
          for (final (index, target) in from.targetsWithDaysIn(texts).indexed)
            Text(
              target,
              key: RuleItemTargetFieldKeys.targetOfDaysFor(index),
              style: textTheme.bodyMedium,
            ),
        ],
      ],
    );
  }
}

abstract final class RuleItemTargetFieldKeys extends WidgetKeys {
  static const Key differsByDay = ValueKey((
    RuleItemTargetFieldKeys,
    #differsByDay,
  ));
  static const Key target = ValueKey((RuleItemTargetFieldKeys, #target));
  static const Key increment = ValueKey((RuleItemTargetFieldKeys, #increment));
  static const Key decrement = ValueKey((RuleItemTargetFieldKeys, #decrement));

  static Key targetOfDaysFor(int index) =>
      ValueKey((RuleItemTargetFieldKeys, #targetOfDaysFor, index));
}
