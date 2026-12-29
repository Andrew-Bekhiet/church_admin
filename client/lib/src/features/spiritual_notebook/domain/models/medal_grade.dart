import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

/// How precious a medal is (medal_def's `grade`): its art takes the
/// grade's colours.
@coreEnum
enum MedalGrade {
  bronze('bronze'),
  silver('silver'),
  gold('gold'),
  diamond('diamond');

  final String wireName;

  const MedalGrade(this.wireName);
}
