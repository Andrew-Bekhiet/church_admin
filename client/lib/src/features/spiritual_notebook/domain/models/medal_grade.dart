import 'package:json_annotation/json_annotation.dart';

/// How precious a medal is (medal_def's `grade`): its art takes the
/// grade's colours.
@JsonEnum(valueField: 'wireName')
enum MedalGrade {
  bronze('bronze', 'برونز'),
  silver('silver', 'فضة'),
  gold('gold', 'دهب'),
  diamond('diamond', 'ماس');

  final String wireName;
  final String label;

  const MedalGrade(this.wireName, this.label);
}
