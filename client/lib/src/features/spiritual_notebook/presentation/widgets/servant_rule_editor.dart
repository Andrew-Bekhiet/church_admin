import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Edits a person's rule for the seven weekdays, limited to the items the stage
/// offers.
class ServantRuleEditor extends StatefulWidget {
  final RuleView rule;
  final bool isSaving;

  /// Called with the first Cairo day the rule applies on and the seven
  /// weekdays.
  final void Function(CairoDay effectiveDate, List<RuleWeekday> weekdays)
  onSave;

  const ServantRuleEditor({
    required this.rule,
    required this.isSaving,
    required this.onSave,
    super.key,
  });

  @override
  State<ServantRuleEditor> createState() => _ServantRuleEditorState();
}

class _ServantRuleEditorState extends State<ServantRuleEditor> {
  static const int _daysPerWeek = 7;

  int _selectedWeekday = 0;
  bool _applyTomorrow = false;
  late Map<int, Map<String, RuleItem>> _draftByWeekday = _draftOf(widget.rule);

  @override
  void didUpdateWidget(covariant ServantRuleEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rule != widget.rule) {
      _draftByWeekday = _draftOf(widget.rule);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final offeredItems = _offeredItemsFor(_selectedWeekday);
    final selectedItems = _draftByWeekday[_selectedWeekday] ?? const {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'يبدأ من:',
              style: textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            ChoiceChip(
              key: ServantRuleEditorKeys.effectiveTodayChip,
              label: const Text('اليوم'),
              selected: !_applyTomorrow,
              onSelected: widget.isSaving
                  ? null
                  : (_) => setState(() => _applyTomorrow = false),
            ),
            ChoiceChip(
              key: ServantRuleEditorKeys.effectiveTomorrowChip,
              label: const Text('غداً'),
              selected: _applyTomorrow,
              onSelected: widget.isSaving
                  ? null
                  : (_) => setState(() => _applyTomorrow = true),
            ),
          ],
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (int day = 0; day < _daysPerWeek; day++)
                ChoiceChip(
                  key: ServantRuleEditorKeys.weekdayChipFor(day),
                  label: Text(NotebookItemCatalog.weekdayLabel(day)),
                  selected: _selectedWeekday == day,
                  onSelected: (_) => setState(() => _selectedWeekday = day),
                ),
            ],
          ),
        ),
        // The light card: on the theme's tan card a switch that is on loses
        // its track, and the target's label does not read.
        Card.outlined(
          color: colorScheme.surfaceContainerLowest,
          child: offeredItems.isEmpty
              ? Padding(
                  padding: const EdgeInsetsDirectional.all(16),
                  child: Text(
                    'لا توجد بنود متاحة لهذا اليوم',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (final (index, offered) in offeredItems.indexed) ...[
                      if (index > 0) const Divider(height: 1),
                      ServantRuleItemTile(
                        offered: offered,
                        selected: selectedItems[offered.key],
                        isSaving: widget.isSaving,
                        onEnabledChanged: (enabled) =>
                            _setItemEnabled(offered, enabled),
                        onTargetChanged: (target) =>
                            _setTarget(offered, target),
                      ),
                    ],
                  ],
                ),
        ),
        FilledButton.icon(
          key: ServantRuleEditorKeys.saveButton,
          onPressed: widget.isSaving ? null : _submit,
          icon: const Icon(Symbols.save),
          label: Text(
            widget.isSaving ? 'جاري الحفظ...' : 'حفظ القانون الروحي',
          ),
        ),
      ],
    );
  }

  Map<int, Map<String, RuleItem>> _draftOf(RuleView rule) => {
    for (int day = 0; day < _daysPerWeek; day++)
      day: {
        for (final item
            in rule.weekdays.firstWhereOrNull((w) => w.weekday == day)?.items ??
                const <RuleItem>[])
          item.key: item,
      },
  };

  List<RuleItem> _offeredItemsFor(int weekday) {
    if (widget.rule.offeredItems.isNotEmpty) {
      return widget.rule.offeredItems;
    }

    return widget.rule.weekdays
            .firstWhereOrNull((w) => w.weekday == weekday)
            ?.items ??
        const [];
  }

  void _setItemEnabled(RuleItem offered, bool enabled) {
    final dayItems = _draftByWeekday[_selectedWeekday];
    if (dayItems == null) return;
    setState(() {
      if (enabled) {
        dayItems[offered.key] = _withTarget(offered, offered.target);
      } else {
        dayItems.remove(offered.key);
      }
    });
  }

  void _setTarget(RuleItem offered, int target) {
    final dayItems = _draftByWeekday[_selectedWeekday];
    if (dayItems == null || target < 1) return;
    setState(() => dayItems[offered.key] = _withTarget(offered, target));
  }

  RuleItem _withTarget(RuleItem item, int target) => RuleItem(
    key: item.key,
    type: item.type,
    target: target < 1 ? 1 : target,
    core: item.core,
  );

  void _submit() {
    final today = CairoDay.today();
    widget.onSave(_applyTomorrow ? today.plusDays(1) : today, [
      for (int day = 0; day < _daysPerWeek; day++)
        RuleWeekday(
          weekday: day,
          items: (_draftByWeekday[day] ?? const {}).values.toList(),
        ),
    ]);
  }
}

abstract final class ServantRuleEditorKeys extends WidgetKeys {
  static const Key effectiveTodayChip = ValueKey(
    (ServantRuleEditorKeys, #effectiveTodayChip),
  );
  static const Key effectiveTomorrowChip = ValueKey(
    (ServantRuleEditorKeys, #effectiveTomorrowChip),
  );
  static const Key saveButton = ValueKey(
    (ServantRuleEditorKeys, #saveButton),
  );

  static Key weekdayChipFor(int weekday) =>
      ValueKey((ServantRuleEditorKeys, #weekdayChipFor, weekday));
}
