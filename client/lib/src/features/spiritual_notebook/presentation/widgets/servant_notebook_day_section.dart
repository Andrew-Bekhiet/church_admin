import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

/// The marks of one day: its water, the counted items as rings, the other
/// items as buttons, then communion and, on today, confession. A free item
/// shows its title, a reading the day's chapters, and an item a rule from
/// above put in the day who put it there.
class ServantNotebookDaySection extends StatelessWidget {
  static const int _countersPerRow = 2;

  final DayView dayView;

  /// What the notebook calls [dayView]'s day: «النهارده», «امبارح» …
  final String dayName;
  final void Function(String itemKey, int value) onMarkItem;
  final VoidCallback onRecordCommunion;

  /// Records confession; without it «الاعتراف» is not offered.
  final VoidCallback? onRecordConfession;

  const ServantNotebookDaySection({
    required this.dayView,
    required this.dayName,
    required this.onMarkItem,
    required this.onRecordCommunion,
    this.onRecordConfession,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final water = dayView.waterItems;
    final counters = dayView.counterItems;
    final checks = dayView.checkItems;
    final editable = dayView.editable;
    final doneChecks = {
      for (final item in checks)
        if (item.isCompleted) item.key,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (water.isNotEmpty)
          ServantWaterToday(
            key: ServantNotebookDaySectionKeys.water,
            title: 'مية $dayName',
            drops: [
              for (final item in water)
                ServantWaterDrop(
                  label: item.shortName,
                  done: item.isCompleted,
                  sublabel: _dropSublabel(item),
                ),
            ],
            onTap: editable
                ? (index) =>
                      onMarkItem(water[index].key, _nextDropValue(water[index]))
                : null,
          ),
        for (final row in counters.slices(_countersPerRow))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              for (final item in row)
                Expanded(
                  child: ServantRingCounter(
                    key: ServantNotebookDaySectionKeys.counterFor(item.key),
                    label: item.name,
                    note: item.cohortSourceBrief,
                    count: item.value,
                    target: item.target,
                    onIncrement: editable
                        ? () => onMarkItem(item.key, item.value + 1)
                        : null,
                    onDecrement: editable
                        ? () => onMarkItem(item.key, item.value - 1)
                        : null,
                  ),
                ),
              if (row.length < _countersPerRow) const Spacer(),
            ],
          ),
        if (checks.isNotEmpty)
          ServantPrayerButtons(
            key: ServantNotebookDaySectionKeys.prayers,
            title: checks.every((item) => item.key.startsWith('prayer_'))
                ? 'باقي الصلوات'
                : 'باقي القانون',
            prayers: [
              for (final item in checks)
                ServantPrayer(
                  id: item.key,
                  label: item.shortName,
                  done: item.isCompleted,
                  note: item.cohortSourceBrief,
                ),
            ],
            onToggle: editable
                ? (itemKey) =>
                      onMarkItem(itemKey, doneChecks.contains(itemKey) ? 0 : 1)
                : null,
          ),
        ServantSacramentButtons(
          onCommunionTap: onRecordCommunion,
          onConfessionTap: onRecordConfession,
        ),
      ],
    );
  }

  /// «اتسقت» or «لسه» for a drop done or not; «١ من ٢» for a counted one.
  String _dropSublabel(DayItem item) => switch (item) {
    DayItem(isCheck: true, isCompleted: true) => 'اتسقت',
    DayItem(isCheck: true) => 'لسه',
    DayItem(:final value, :final target) =>
      '${value.inArabicDigits} من ${target.inArabicDigits}',
  };

  /// A tap toggles a drop done or not, and counts a counted one up to its
  /// target, then back to none.
  int _nextDropValue(DayItem item) => switch (item) {
    DayItem(isCompleted: true) => 0,
    DayItem(isCheck: true) => 1,
    DayItem(:final value) => value + 1,
  };
}

abstract final class ServantNotebookDaySectionKeys extends WidgetKeys {
  static const Key water = ValueKey((ServantNotebookDaySectionKeys, #water));
  static const Key prayers = ValueKey(
    (ServantNotebookDaySectionKeys, #prayers),
  );

  static Key counterFor(String itemKey) =>
      ValueKey((ServantNotebookDaySectionKeys, #counterFor, itemKey));
}
