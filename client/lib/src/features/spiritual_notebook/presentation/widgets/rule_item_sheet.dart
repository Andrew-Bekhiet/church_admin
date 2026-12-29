import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/rule_item_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/bring_into_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_error_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/remove_rule_item_button.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_target_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/weekday_chips.dart';
import 'package:material_ui/material_ui.dart';

class RuleItemSheet extends StatefulWidget {
  static Future<RuleItemEdit?> show(
    BuildContext context, {
    required RuleEntry entry,
  }) => showModalBottomSheet<RuleItemEdit>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => RuleItemSheet(key: RuleItemSheetKeys.self, entry: entry),
  );

  final RuleEntry entry;

  const RuleItemSheet({required this.entry, super.key});

  @override
  State<RuleItemSheet> createState() => _RuleItemSheetState();
}

class _RuleItemSheetState extends State<RuleItemSheet> {
  late final _form = RuleItemFormController(entry: widget.entry);
  final _daysSection = GlobalKey();
  final _targetSection = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    final item = widget.entry.item;

    return Padding(
      padding: EdgeInsetsDirectional.only(
        // With the keyboard up the navigation bar's padding is none.
        bottom:
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.only(
          start: 20,
          end: 20,
          bottom: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(
              item.nameInRuleIn(texts),
              key: RuleItemSheetKeys.name,
              style: TextTheme.of(context).titleLarge,
            ),
            AdvancedFieldBuilder<Set<CoreWeekday>, RuleItemError>(
              key: _daysSection,
              field: _form.days,
              builder: (_, state, _) => WeekdayChips(
                days: state.value,
                error: state.error?.messageIn(texts, item),
                onChanged: _form.days.setValue,
              ),
            ),
            if (!item.isCheck)
              RuleItemTargetField(key: _targetSection, form: _form),
            FilledButton(
              key: RuleItemSheetKeys.done,
              style: SpiritualNotebookColors.of(context).submitButtonStyle,
              onPressed: () async {
                await _submit();
              },
              child: Text(texts.notebook.actions.done),
            ),
            if (widget.entry is HeldRuleEntry)
              RemoveRuleItemButton(
                key: RuleItemSheetKeys.remove,
                onPressed: () => context.popIfCurrent(RemoveRuleItem(item)),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final edit = await _form.validatedEdit();
    if (edit != null) {
      if (mounted) context.popIfCurrent(edit);

      return;
    }
    // The target's error is above the lines of its days.
    await (_form.days.error != null
        ? _daysSection.bringIntoView()
        : _targetSection.bringIntoView(alignment: 0));
  }

  @override
  void dispose() {
    _form.dispose();

    super.dispose();
  }
}

abstract final class RuleItemSheetKeys extends WidgetKeys {
  static const Key self = ValueKey((RuleItemSheetKeys, #self));
  static const Key name = ValueKey((RuleItemSheetKeys, #name));
  static const Key done = ValueKey((RuleItemSheetKeys, #done));
  static const Key remove = ValueKey((RuleItemSheetKeys, #remove));
}
