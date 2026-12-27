import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_condition.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_condition_type.dart';

extension MedalConditionInWords on MedalCondition {
  /// What earns it, in words («تكمّل نوتتك ٧ أيام ورا بعض.»); null for a type
  /// this app does not know.
  String? earnedByIn(Translations translations) {
    final texts = translations.notebookMedals.earnedBy;

    return switch (type) {
      MedalConditionType.longestStreak => texts.longestStreak(count: atLeast),
      MedalConditionType.completeDays => texts.completeDays(count: atLeast),
      MedalConditionType.treeStage => texts.treeStage(
        stage: atLeast.inArabicDigits,
      ),
      MedalConditionType.fruits when atLeast == 1 => texts.firstFruit,
      MedalConditionType.fruits => texts.fruits(count: atLeast),
      MedalConditionType.level
          when atLeast >= 1 && atLeast <= texts.levelOrdinals.length =>
        texts.level(ordinal: texts.levelOrdinals[atLeast - 1]),
      MedalConditionType.level => texts.laterLevel(
        level: atLeast.inArabicDigits,
      ),
      null => null,
    };
  }
}

extension MedalConditionTypeInWords on MedalConditionType {
  /// [count] of what this type counts, with Arabic's count words: «يومين»,
  /// «٥ أيام», «١١ ثمرة».
  String amountIn(Translations translations, int count) {
    final texts = translations.notebookMedals.amount;

    return switch (this) {
      MedalConditionType.longestStreak ||
      MedalConditionType.completeDays => texts.days(count: count),
      MedalConditionType.treeStage => texts.stages(count: count),
      MedalConditionType.fruits => texts.fruits(count: count),
      MedalConditionType.level => texts.levels(count: count),
    };
  }
}
