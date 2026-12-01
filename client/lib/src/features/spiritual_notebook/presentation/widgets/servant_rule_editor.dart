import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantRuleEditor extends StatefulWidget {
  final RuleView rule;
  final bool isSaving;
  final void Function(String effectiveDate, List<RuleWeekday> weekdays) onSave;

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
  late Map<int, Map<String, RuleItem>> _draftByWeekday;

  @override
  void initState() {
    super.initState();
    _draftByWeekday = _buildDraft(widget.rule);
  }

  @override
  void didUpdateWidget(covariant ServantRuleEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rule != widget.rule) {
      _draftByWeekday = _buildDraft(widget.rule);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final availableItems = _availableItemsFor(_selectedWeekday);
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
        Card.outlined(
          child: availableItems.isEmpty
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
                    for (int i = 0; i < availableItems.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      SwitchListTile(
                        key: ServantRuleEditorKeys.itemToggleFor(
                          availableItems[i].key,
                        ),
                        secondary: Icon(
                          NotebookItemCatalog.iconFor(availableItems[i].key),
                        ),
                        title: Text(
                          NotebookItemCatalog.labelFor(availableItems[i].key),
                        ),
                        subtitle:
                            selectedItems[availableItems[i].key] != null &&
                                availableItems[i].type != 'check'
                            ? Text(
                                'الهدف: ${selectedItems[availableItems[i].key]?.target ?? availableItems[i].target}',
                              )
                            : null,
                        value: selectedItems.containsKey(availableItems[i].key),
                        onChanged: widget.isSaving
                            ? null
                            : (enabled) =>
                                  _toggleItem(availableItems[i], enabled),
                      ),
                      if (selectedItems[availableItems[i].key]
                          case final activeItem?
                          when availableItems[i].type != 'check')
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 16,
                            end: 8,
                            bottom: 8,
                          ),
                          child: Row(
                            spacing: 8,
                            children: [
                              Expanded(
                                child: Text(
                                  'الهدف اليومي',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              IconButton(
                                key: ServantRuleEditorKeys.decrementTargetFor(
                                  activeItem.key,
                                ),
                                tooltip: 'تقليل الهدف',
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                icon: const Icon(Symbols.remove),
                                onPressed:
                                    widget.isSaving || activeItem.target <= 1
                                    ? null
                                    : () => _adjustTarget(activeItem, -1),
                              ),
                              Text(
                                '${activeItem.target}',
                                style: textTheme.titleMedium,
                              ),
                              IconButton(
                                key: ServantRuleEditorKeys.incrementTargetFor(
                                  activeItem.key,
                                ),
                                tooltip: 'زيادة الهدف',
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                icon: const Icon(Symbols.add),
                                onPressed: widget.isSaving
                                    ? null
                                    : () => _adjustTarget(activeItem, 1),
                              ),
                            ],
                          ),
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

  Map<int, Map<String, RuleItem>> _buildDraft(RuleView rule) {
    final draft = <int, Map<String, RuleItem>>{};
    for (int day = 0; day < _daysPerWeek; day++) {
      final weekday = rule.weekdays.firstWhereOrNull((w) => w.weekday == day);
      draft[day] = {
        if (weekday != null)
          for (final item in weekday.items) item.key: item,
      };
    }

    return draft;
  }

  List<RuleItem> _availableItemsFor(int weekday) {
    if (widget.rule.offeredItems.isNotEmpty) {
      return widget.rule.offeredItems;
    }

    return widget.rule.weekdays
            .firstWhereOrNull((w) => w.weekday == weekday)
            ?.items ??
        const [];
  }

  void _toggleItem(RuleItem template, bool enabled) {
    final dayItems = _draftByWeekday[_selectedWeekday];
    if (dayItems == null) return;
    setState(() {
      if (enabled) {
        dayItems[template.key] = RuleItem(
          key: template.key,
          type: template.type,
          target: template.target < 1 ? 1 : template.target,
          core: template.core,
        );
      } else {
        dayItems.remove(template.key);
      }
    });
  }

  void _adjustTarget(RuleItem item, int delta) {
    final dayItems = _draftByWeekday[_selectedWeekday];
    final nextTarget = item.target + delta;
    if (dayItems == null || nextTarget < 1) return;
    setState(() {
      dayItems[item.key] = RuleItem(
        key: item.key,
        type: item.type,
        target: nextTarget,
        core: item.core,
      );
    });
  }

  void _submit() {
    final today = clock.now();
    final targetDate = _applyTomorrow
        ? today.add(const Duration(days: 1))
        : today;
    final effectiveDate = NotebookItemCatalog.formatIsoDay(targetDate);
    final weekdays = [
      for (int day = 0; day < _daysPerWeek; day++)
        RuleWeekday(
          weekday: day,
          items: (_draftByWeekday[day] ?? const {}).values.toList(),
        ),
    ];
    widget.onSave(effectiveDate, weekdays);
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
  static Key itemToggleFor(String itemKey) =>
      ValueKey((ServantRuleEditorKeys, #itemToggleFor, itemKey));
  static Key decrementTargetFor(String itemKey) =>
      ValueKey((ServantRuleEditorKeys, #decrementTargetFor, itemKey));
  static Key incrementTargetFor(String itemKey) =>
      ValueKey((ServantRuleEditorKeys, #incrementTargetFor, itemKey));
}
