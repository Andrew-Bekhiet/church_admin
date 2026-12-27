import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// What a medal's condition counts (medal_def's `condition.type`).
@coreEnum
enum MedalConditionType {
  longestStreak('longest_streak'),
  completeDays('complete_days'),
  treeStage('tree_stage'),
  fruits('fruits'),
  level('level');

  final String wireName;

  const MedalConditionType(this.wireName);

  /// What earns a medal of this type at [atLeast], worded as the medals'
  /// own descriptions are («تكمّل نوتتك ٧ أيام ورا بعض.»).
  String earnedBy(int atLeast) {
    final texts = t.notebookMedals.earnedBy;

    return switch (this) {
      longestStreak => texts.longestStreak(count: atLeast),
      completeDays => texts.completeDays(count: atLeast),
      treeStage => texts.treeStage(stage: atLeast),
      fruits when atLeast == 1 => texts.firstFruit,
      fruits => texts.fruits(count: atLeast),
      level when atLeast >= 1 && atLeast <= texts.levelOrdinals.length =>
        texts.level(ordinal: texts.levelOrdinals[atLeast - 1]),
      level => texts.laterLevel(level: atLeast),
    };
  }

  /// [count] of what this type counts, with Arabic's count words: «يومين»,
  /// «٥ أيام», «١١ ثمرة».
  String amountInWords(int count) {
    final amounts = t.notebookMedals.amount;

    return switch (this) {
      longestStreak || completeDays => amounts.days(count: count),
      treeStage => amounts.stages(count: count),
      fruits => amounts.fruits(count: count),
      level => amounts.levels(count: count),
    };
  }
}
