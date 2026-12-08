import 'package:collection/collection.dart';

/// How precious a medal is (medal_def's `grade`): its art takes the
/// grade's colours.
enum MedalGrade {
  bronze('bronze', 'برونز'),
  silver('silver', 'فضة'),
  gold('gold', 'دهب'),
  diamond('diamond', 'ماس');

  /// The grade of [raw]; null for one this app does not know, which draws
  /// neutral.
  static MedalGrade? tryParse(String? raw) =>
      values.firstWhereOrNull((grade) => grade.wireName == raw);

  final String wireName;
  final String label;

  const MedalGrade(this.wireName, this.label);
}
