import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_category.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_condition.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_condition_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_grade.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_progress.dart';

/// Medals as the Core sends them, in medal_def's order: two earned, three
/// locked, over three categories.
abstract final class MedalFixtures {
  static const EarnedMedal streak7 = EarnedMedal(
    key: 'streak_7',
    category: MedalCategory.streak,
    grade: MedalGrade.bronze,
    awardedOn: CairoDay(year: 2026, month: 11, day: 21),
  );
  static const EarnedMedal complete10 = EarnedMedal(
    key: 'complete_10',
    category: MedalCategory.completeDays,
    grade: MedalGrade.bronze,
    awardedOn: CairoDay(year: 2026, month: 12, day: 3),
  );
  static const LockedMedal streak30 = LockedMedal(
    key: 'streak_30',
    category: MedalCategory.streak,
    grade: MedalGrade.silver,
    condition: MedalCondition(
      type: MedalConditionType.longestStreak,
      atLeast: 30,
    ),
    progress: MedalProgress(value: 9, goal: 30),
  );
  static const LockedMedal complete50 = LockedMedal(
    key: 'complete_50',
    category: MedalCategory.completeDays,
    grade: MedalGrade.silver,
    condition: MedalCondition(
      type: MedalConditionType.completeDays,
      atLeast: 50,
    ),
    progress: MedalProgress(value: 47, goal: 50),
  );
  static const LockedMedal level8 = LockedMedal(
    key: 'level_8',
    category: MedalCategory.level,
    grade: MedalGrade.diamond,
    condition: MedalCondition(type: MedalConditionType.level, atLeast: 8),
    progress: MedalProgress(value: 2, goal: 8),
  );

  /// [complete10] is the last earned, [complete50] the closest to its goal.
  static const MedalCollection some = MedalCollection(
    earned: [streak7, complete10],
    locked: [streak30, complete50, level8],
  );
}
