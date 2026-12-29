import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// How precious a medal is (medal_def's `grade`): its art takes the
/// grade's colours.
@coreEnum
enum MedalGrade {
  bronze('bronze', 'برونز'),
  silver('silver', 'فضة'),
  gold('gold', 'دهب'),
  diamond('diamond', 'ماس');

  final String wireName;
  final String label;

  const MedalGrade(this.wireName, this.label);
}
