import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:intl/intl.dart';

/// What a medal's condition counts (medal_def's `condition.type`).
@coreEnum
enum MedalConditionType {
  longestStreak('longest_streak'),
  completeDays('complete_days'),
  treeStage('tree_stage'),
  fruits('fruits'),
  level('level');

  static const String _locale = 'ar_EG';

  static const List<String> _levelInWords = [
    'الأول',
    'التاني',
    'التالت',
    'الرابع',
    'الخامس',
    'السادس',
    'السابع',
    'التامن',
    'التاسع',
    'العاشر',
  ];

  final String wireName;

  const MedalConditionType(this.wireName);

  /// What earns a medal of this type at [atLeast], worded as the medals'
  /// own descriptions are («تكمّل نوتتك ٧ أيام ورا بعض.»).
  String earnedBy(int atLeast) => switch (this) {
    longestStreak => 'تكمّل نوتتك ${amountInWords(atLeast)} ورا بعض.',
    completeDays => 'تكمّل ${amountInWords(atLeast)} في نوتتك.',
    treeStage => t.notebookMedals.earnedBy.treeStage(
      stage: atLeast.inArabicDigits,
    ),
    fruits when atLeast == 1 => t.notebookMedals.earnedBy.firstFruit,
    fruits => 'شجرتك تطرح ${amountInWords(atLeast)}.',
    level when atLeast >= 1 && atLeast <= _levelInWords.length =>
      t.notebookMedals.earnedBy.level(ordinal: _levelInWords[atLeast - 1]),
    level => t.notebookMedals.earnedBy.level(ordinal: atLeast.inArabicDigits),
  };

  /// [count] of what this type counts, with Arabic's count words: «يومين»,
  /// «٥ أيام», «١١ ثمرة».
  String amountInWords(int count) => switch (this) {
    longestStreak || completeDays => _counted(
      count,
      one: 'يوم',
      two: 'يومين',
      few: 'أيام',
      many: 'يوم',
    ),
    treeStage => _counted(
      count,
      one: 'مرحلة',
      two: 'مرحلتين',
      few: 'مراحل',
      many: 'مرحلة',
    ),
    fruits => _counted(
      count,
      one: 'ثمرة',
      two: 'ثمرتين',
      few: 'ثمرات',
      many: 'ثمرة',
    ),
    level => _counted(
      count,
      one: 'مستوى',
      two: 'مستويين',
      few: 'مستويات',
      many: 'مستوى',
    ),
  };

  // [one] and [two] stand alone; [few] (3 to 10) and [many] follow the
  // number.
  String _counted(
    int count, {
    required String one,
    required String two,
    required String few,
    required String many,
  }) => Intl.plural(
    count,
    one: one,
    two: two,
    few: '${count.inArabicDigits} $few',
    other: '${count.inArabicDigits} $many',
    locale: _locale,
  );
}
