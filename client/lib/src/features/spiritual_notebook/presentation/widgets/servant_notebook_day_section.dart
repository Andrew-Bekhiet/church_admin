import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/sacrament_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_prayer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_water_drop.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_day_questions.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_day_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_prayer_buttons.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_ring_counter.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_sacrament_buttons.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_water_today.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

/// The marks of one day: its water, the counted items as rings, its
/// questions, its verses, the other items as buttons, then communion and, on today,
/// confession. A free item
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

  /// Without it no question shows.
  final ValueChanged<DayItem>? onOpenQuestion;
  final Set<String> waitingQuestions;

  /// The sacrament being recorded, if one is.
  final SacramentKind? recording;

  const ServantNotebookDaySection({
    required this.dayView,
    required this.dayName,
    required this.onMarkItem,
    required this.onRecordCommunion,
    this.waitingQuestions = const {},
    this.onRecordConfession,
    this.onOpenQuestion,
    this.recording,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final water = dayView.waterItems;
    final counters = dayView.counterItems;
    final checks = dayView.checkItems;
    final questions = dayView.questionItems;
    final verses = dayView.verseItems;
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
            title: texts.notebookDay.water.title(dayName: dayName),
            drops: [
              for (final item in water)
                ServantWaterDrop(
                  label: item.shortNameIn(texts),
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
                    label: item.nameIn(texts),
                    note: item.cohortSourceBriefIn(texts),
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
        if (onOpenQuestion case final open? when questions.isNotEmpty)
          ServantDayQuestions(
            questions: questions,
            dayName: dayName,
            onOpen: open,
            canWrite: editable,
            waiting: waitingQuestions,
          ),
        if (verses.isNotEmpty)
          ServantDayVerses(
            key: ServantNotebookDaySectionKeys.verses,
            items: verses,
            dayName: dayName,
            onToggle: editable
                ? (item) => onMarkItem(item.key, item.isCompleted ? 0 : 1)
                : null,
          ),
        if (checks.isNotEmpty)
          ServantPrayerButtons(
            key: ServantNotebookDaySectionKeys.prayers,
            title: checks.every((item) => item.isPrayer)
                ? texts.notebookDay.checks.otherPrayers
                : texts.notebookDay.checks.restOfRule,
            prayers: [
              for (final item in checks)
                ServantPrayer(
                  id: item.key,
                  label: item.shortNameIn(texts),
                  done: item.isCompleted,
                  note: item.cohortSourceBriefIn(texts),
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
          recording: recording,
        ),
      ],
    );
  }

  String _dropSublabel(DayItem item) => switch (item) {
    DayItem(isCheck: true, isCompleted: true) => t.notebookDay.water.watered,
    DayItem(isCheck: true) => t.notebookDay.water.notYet,
    DayItem(:final value, :final target) => t.notebook.valueOfGoal(
      value: value,
      goal: target,
    ),
  };

  // A tap toggles a drop done or not, and counts a counted one up to its
  // target, then back to none.
  int _nextDropValue(DayItem item) => switch (item) {
    DayItem(isCompleted: true) => 0,
    DayItem(isCheck: true) => 1,
    DayItem(:final value) => value + 1,
  };
}

abstract final class ServantNotebookDaySectionKeys extends WidgetKeys {
  static const Key water = ValueKey((ServantNotebookDaySectionKeys, #water));
  static const Key verses = ValueKey((ServantNotebookDaySectionKeys, #verses));
  static const Key prayers = ValueKey(
    (ServantNotebookDaySectionKeys, #prayers),
  );

  static Key counterFor(String itemKey) =>
      ValueKey((ServantNotebookDaySectionKeys, #counterFor, itemKey));
}
