import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Edits a person's rule for the seven weekdays: the items the stage
/// offers, and his free items and readings.
class ServantRuleEditor extends StatefulWidget {
  final RuleView rule;
  final bool isSaving;

  /// The free items and readings «+ بند» added; each goes on every day of
  /// the week when it arrives.
  final List<RuleItem> addedItems;

  /// Opens «+ بند»; null hides it (group rules off).
  final VoidCallback? onAddItem;

  /// Called with the first Cairo day the rule applies on and the seven
  /// weekdays.
  final void Function(CairoDay effectiveDate, List<RuleWeekday> weekdays)
  onSave;

  const ServantRuleEditor({
    required this.rule,
    required this.isSaving,
    required this.onSave,
    this.addedItems = const [],
    this.onAddItem,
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

      return;
    }
    for (final item in widget.addedItems.whereNot(
      oldWidget.addedItems.contains,
    )) {
      for (final dayItems in _draftByWeekday.values) {
        dayItems[item.key] = item;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final listedItems = _listedItemsFor(_selectedWeekday);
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
              label: const Text('النهارده'),
              selected: !_applyTomorrow,
              onSelected: widget.isSaving
                  ? null
                  : (_) => setState(() => _applyTomorrow = false),
            ),
            ChoiceChip(
              key: ServantRuleEditorKeys.effectiveTomorrowChip,
              label: const Text('بكرة'),
              selected: _applyTomorrow,
              onSelected: widget.isSaving
                  ? null
                  : (_) => setState(() => _applyTomorrow = true),
            ),
          ],
        ),
        RuleWeekdaysEditor(
          selectedWeekday: _selectedWeekday,
          items: listedItems,
          dayItems: selectedItems,
          isSaving: widget.isSaving,
          emptyText: 'لا توجد بنود متاحة لهذا اليوم',
          onWeekdaySelected: (day) => setState(() => _selectedWeekday = day),
          onItemEnabledChanged: _setItemEnabled,
          onTargetChanged: _setTarget,
        ),
        if (widget.onAddItem case final addItem?)
          OutlinedButton(
            key: ServantRuleEditorKeys.addItem,
            onPressed: widget.isSaving ? null : addItem,
            child: const Text('+ بند'),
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
        for (final item in widget.addedItems) item.key: item,
      },
  };

  /// What [weekday] lists: the items the stage offers (else the day's own),
  /// then his free items and readings and those «+ بند» added, each once.
  List<RuleItem> _listedItemsFor(int weekday) {
    final rule = widget.rule;
    final offered = rule.offeredItems.isNotEmpty
        ? rule.offeredItems
        : rule.weekdays.firstWhereOrNull((w) => w.weekday == weekday)?.items ??
              const <RuleItem>[];

    return EqualitySet<RuleItem>.from(
      EqualityBy<RuleItem, String>((item) => item.key),
      [
        ...offered,
        ...rule.weekdays
            .expand((day) => day.items)
            .where((item) => item.title != null || item.reading != null),
        ...widget.addedItems,
      ],
    ).toList();
  }

  void _setItemEnabled(RuleItem offered, {required bool enabled}) {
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

  /// [item] with a daily target from 1 up to its highest.
  RuleItem _withTarget(RuleItem item, int target) => item.copyWith(
    target: switch (item.maxTarget) {
      final max? when target > max => max,
      _ when target < 1 => 1,
      _ => target,
    },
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
  static const Key addItem = ValueKey((ServantRuleEditorKeys, #addItem));
}
