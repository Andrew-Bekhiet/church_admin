import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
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
    final textTheme = TextTheme.of(context);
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
            Text(item.name, style: textTheme.titleLarge),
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
              Column(
                key: _targetSection,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text(
                    item.reading == null ? 'الهدف اليومي' : 'إصحاحات في اليوم',
                    key: RuleItemSheetKeys.targetTitle,
                    style: textTheme.titleSmall,
                  ),
                  ListenableBuilder(
                    listenable: _form.target,
                    builder: (context, _) => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        IconButton(
                          key: RuleItemSheetKeys.decrement,
                          tooltip: 'تقليل الهدف',
                          icon: const Icon(Symbols.remove),
                          onPressed: _form.canStepTarget(-1)
                              ? () => _form.stepTarget(-1)
                              : null,
                        ),
                        Expanded(
                          child: AdvancedTextInput<RuleItemError>(
                            key: RuleItemSheetKeys.target,
                            field: _form.target,
                            translateError: (error) => error.messageFor(item),
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            errorMaxLines: 3,
                          ),
                        ),
                        IconButton(
                          key: RuleItemSheetKeys.increment,
                          tooltip: 'زيادة الهدف',
                          icon: const Icon(Symbols.add),
                          onPressed: _form.canStepTarget(1)
                              ? () => _form.stepTarget(1)
                              : null,
                        ),
                      ],
                    ),
                  ),
                  if (widget.entry case HeldRuleEntry(
                    held: GroupedRuleItem(target: null),
                  ))
                    Text(
                      'مختلف حسب اليوم: لو غيّرت الرقم هنا، يبقى لكل الأيام',
                      key: RuleItemSheetKeys.differsByDay,
                      style: textTheme.bodySmall,
                    ),
                ],
              ),
            FilledButton(
              key: RuleItemSheetKeys.done,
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
  static const Key targetTitle = ValueKey((RuleItemSheetKeys, #targetTitle));
  static const Key differsByDay = ValueKey((RuleItemSheetKeys, #differsByDay));
  static const Key target = ValueKey((RuleItemSheetKeys, #target));
  static const Key increment = ValueKey((RuleItemSheetKeys, #increment));
  static const Key decrement = ValueKey((RuleItemSheetKeys, #decrement));
  static const Key done = ValueKey((RuleItemSheetKeys, #done));
  static const Key remove = ValueKey((RuleItemSheetKeys, #remove));
}
