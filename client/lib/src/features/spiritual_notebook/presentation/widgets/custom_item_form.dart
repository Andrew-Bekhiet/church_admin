import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_stepper.dart';
import 'package:material_ui/material_ui.dart';

/// «بند حر»: a title the servant writes, done («علامة») or counted
/// («عدد») up to a daily target.
class CustomItemForm extends StatefulWidget {
  final ValueChanged<NewCustomItem> onSubmit;

  const CustomItemForm({required this.onSubmit, super.key});

  @override
  State<CustomItemForm> createState() => _CustomItemFormState();
}

class _CustomItemFormState extends State<CustomItemForm> {
  final _title = TextEditingController();

  CoreItemType _type = CoreItemType.check;
  int _target = 1;
  bool _showsTitleError = false;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookRules;
    final textTheme = TextTheme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        TextField(
          key: CustomItemFormKeys.title,
          controller: _title,
          maxLength: NewCustomItem.maxTitleLength,
          decoration: InputDecoration(
            labelText: texts.customItem.title,
            errorText: _showsTitleError ? texts.customItem.titleMissing : null,
          ),
          onChanged: (_) {
            if (_showsTitleError) setState(() => _showsTitleError = false);
          },
        ),
        SegmentedButton<CoreItemType>(
          segments: [
            ButtonSegment(
              value: CoreItemType.check,
              label: Text(
                texts.customItem.check,
                key: CustomItemFormKeys.typeFor(CoreItemType.check),
              ),
            ),
            ButtonSegment(
              value: CoreItemType.count,
              label: Text(
                texts.customItem.count,
                key: CustomItemFormKeys.typeFor(CoreItemType.count),
              ),
            ),
          ],
          selected: {_type},
          onSelectionChanged: (types) => setState(() => _type = types.first),
        ),
        if (_type == CoreItemType.count)
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  texts.customItem.dailyTarget,
                  style: textTheme.bodyMedium,
                ),
              ),
              NotebookStepper(
                decrementKey: CustomItemFormKeys.decrementTarget,
                incrementKey: CustomItemFormKeys.incrementTarget,
                decrementTooltip: texts.targetStepper.decrease,
                incrementTooltip: texts.targetStepper.increase,
                onDecrement: _target <= 1
                    ? null
                    : () => setState(() => _target--),
                onIncrement: _target < RuleItem.maxDailyTarget
                    ? () => setState(() => _target++)
                    : null,
                child: Text(
                  _target.inArabicDigits,
                  key: CustomItemFormKeys.target,
                  style: textTheme.titleMedium,
                ),
              ),
            ],
          ),
        FilledButton(
          key: CustomItemFormKeys.submit,
          style: SpiritualNotebookColors.of(context).submitButtonStyle,
          onPressed: _submit,
          child: Text(texts.customItem.submit),
        ),
      ],
    );
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _showsTitleError = true);

      return;
    }
    widget.onSubmit(NewCustomItem(title: title, type: _type, target: _target));
  }

  @override
  void dispose() {
    _title.dispose();

    super.dispose();
  }
}

abstract final class CustomItemFormKeys extends WidgetKeys {
  static const Key title = ValueKey((CustomItemFormKeys, #title));
  static const Key target = ValueKey((CustomItemFormKeys, #target));
  static const Key decrementTarget = ValueKey(
    (CustomItemFormKeys, #decrementTarget),
  );
  static const Key incrementTarget = ValueKey(
    (CustomItemFormKeys, #incrementTarget),
  );
  static const Key submit = ValueKey((CustomItemFormKeys, #submit));

  static Key typeFor(CoreItemType type) =>
      ValueKey((CustomItemFormKeys, #typeFor, type));
}
