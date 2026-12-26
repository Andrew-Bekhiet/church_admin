import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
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
    builder: (context) =>
        RuleItemSheet(key: RuleItemSheetKeys.self, entry: entry),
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
    final item = widget.entry.item;

    return Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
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
            Text(item.name, style: TextTheme.of(context).titleLarge),
            AdvancedFieldBuilder<Set<int>, RuleItemError>(
              key: _daysSection,
              field: _form.days,
              builder: (context, state, _) => WeekdayChips(
                days: state.value,
                error: state.error?.messageFor(item),
                onChanged: _form.days.setValue,
              ),
            ),
            if (!item.isCheck)
              RuleItemTargetFields(key: _targetSection, form: _form),
            FilledButton(
              key: RuleItemSheetKeys.done,
              style: SpiritualNotebookColors.of(context).doneButtonStyle,
              onPressed: () async {
                await _submit();
              },
              child: const Text('تمام'),
            ),
            if (widget.entry is HeldRuleEntry)
              TextButton(
                key: RuleItemSheetKeys.remove,
                style: TextButton.styleFrom(
                  foregroundColor: ColorScheme.of(context).error,
                ),
                onPressed: () => _close(const RemoveRuleItem()),
                child: const Text('شيل البند'),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final edit = await _form.validatedEdit();
    if (edit != null) return _close(edit);
    await _revealFirstError();
  }

  /// Focus would not do it: only a text field scrolls to itself.
  Future<void> _revealFirstError() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final section = _form.days.error != null ? _daysSection : _targetSection;
    if (section.currentContext case final shown? when shown.mounted) {
      await Scrollable.ensureVisible(shown, alignment: 1);
    }
  }

  /// Once only: a second tap would close the screen behind the sheet.
  void _close(RuleItemEdit edit) {
    if (!mounted || !(ModalRoute.isCurrentOf(context) ?? false)) return;
    Navigator.of(context).pop(edit);
  }

  @override
  void dispose() {
    _form.dispose();

    super.dispose();
  }
}

abstract final class RuleItemSheetKeys extends WidgetKeys {
  static const Key self = ValueKey((RuleItemSheetKeys, #self));
  static const Key differsByDay = ValueKey((RuleItemSheetKeys, #differsByDay));
  static const Key target = ValueKey((RuleItemSheetKeys, #target));
  static const Key increment = ValueKey((RuleItemSheetKeys, #increment));
  static const Key decrement = ValueKey((RuleItemSheetKeys, #decrement));
  static const Key done = ValueKey((RuleItemSheetKeys, #done));
  static const Key remove = ValueKey((RuleItemSheetKeys, #remove));

  static Key targetOfDaysFor(int index) =>
      ValueKey((RuleItemSheetKeys, #targetOfDaysFor, index));
}
