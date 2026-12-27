import 'package:church_admin/src/core/l10n/strings.g.dart';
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

  String get label => t.notebookMedals.grade(grade: this);

  const MedalGrade(this.wireName);
}
