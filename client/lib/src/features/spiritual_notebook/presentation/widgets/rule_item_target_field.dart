import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class RuleItemTargetField extends StatelessWidget {
  final RuleItemFormController form;

  const RuleItemTargetField({required this.form, super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final entry = form.entry;
    final item = entry.item;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        ListenableBuilder(
          listenable: form.target,
          builder: (context, _) => NotebookStepper(
            crossAxisAlignment: CrossAxisAlignment.start,
            decrementKey: RuleItemTargetFieldKeys.decrement,
            incrementKey: RuleItemTargetFieldKeys.increment,
            decrementTooltip: 'تقليل الهدف',
            incrementTooltip: 'زيادة الهدف',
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
                translateError: (error) => error.messageFor(item),
                labelText: item.reading == null
                    ? 'الهدف اليومي'
                    : 'إصحاحات في اليوم',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                errorMaxLines: 3,
              ),
            ),
          ),
        ),
        if (entry.lastHeld case final from? when from.commonTarget == null) ...[
          Text(
            'مختلف حسب اليوم: لو غيّرت الرقم هنا، يبقى لكل الأيام',
            key: RuleItemTargetFieldKeys.differsByDay,
            style: textTheme.bodySmall,
          ),
          for (final (index, target) in from.targetsWithDaysInWords.indexed)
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
