import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class RuleItemTargetFields extends StatelessWidget {
  final RuleItemFormController form;

  const RuleItemTargetFields({required this.form, super.key});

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
          builder: (context, _) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              IconButton(
                key: RuleItemSheetKeys.decrement,
                tooltip: 'تقليل الهدف',
                icon: const Icon(Symbols.remove),
                onPressed: form.canStepTarget(-1)
                    ? () => form.stepTarget(-1)
                    : null,
              ),
              Expanded(
                child: AdvancedTextInput<RuleItemError>(
                  key: RuleItemSheetKeys.target,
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
              IconButton(
                key: RuleItemSheetKeys.increment,
                tooltip: 'زيادة الهدف',
                icon: const Icon(Symbols.add),
                onPressed: form.canStepTarget(1)
                    ? () => form.stepTarget(1)
                    : null,
              ),
            ],
          ),
        ),
        if (entry case HeldRuleEntry(:final held) when held.target == null) ...[
          Text(
            'مختلف حسب اليوم: لو غيّرت الرقم هنا، يبقى لكل الأيام',
            key: RuleItemSheetKeys.differsByDay,
            style: textTheme.bodySmall,
          ),
          for (final (index, target) in held.targetsWithDaysInWords.indexed)
            Text(
              target,
              key: RuleItemSheetKeys.targetOfDaysFor(index),
              style: textTheme.bodyMedium,
            ),
        ],
      ],
    );
  }
}
