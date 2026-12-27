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
}
