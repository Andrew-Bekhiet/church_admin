import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_condition_type.dart';

extension MedalConditionTypeInWords on MedalConditionType {
  /// What earns a medal of this type at [atLeast], worded as the medals'
  /// own descriptions are («تكمّل نوتتك ٧ أيام ورا بعض.»).
  String earnedByIn(Translations translations, int atLeast) {
    final texts = translations.notebookMedals.earnedBy;

    return switch (this) {
      MedalConditionType.longestStreak => texts.longestStreak(count: atLeast),
      MedalConditionType.completeDays => texts.completeDays(count: atLeast),
      MedalConditionType.treeStage => texts.treeStage(stage: atLeast),
      MedalConditionType.fruits when atLeast == 1 => texts.firstFruit,
      MedalConditionType.fruits => texts.fruits(count: atLeast),
      MedalConditionType.level
          when atLeast >= 1 && atLeast <= texts.levelOrdinals.length =>
        texts.level(ordinal: texts.levelOrdinals[atLeast - 1]),
      MedalConditionType.level => texts.laterLevel(level: atLeast),
    };
  }

  /// [count] of what this type counts, with Arabic's count words: «يومين»,
  /// «٥ أيام», «١١ ثمرة».
  String amountIn(Translations texts, int count) {
    final amounts = texts.notebookMedals.amount;

    return switch (this) {
      MedalConditionType.longestStreak ||
      MedalConditionType.completeDays => amounts.days(count: count),
      MedalConditionType.treeStage => amounts.stages(count: count),
      MedalConditionType.fruits => amounts.fruits(count: count),
      MedalConditionType.level => amounts.levels(count: count),
    };
  }
}
