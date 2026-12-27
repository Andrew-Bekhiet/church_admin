import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_progress.dart';

extension MedalProgressInWords on MedalProgress {
  /// «٩ من ٣٠».
  String valueOfGoalIn(Translations texts) => texts.notebook.valueOfGoal(
    value: value.inArabicDigits,
    goal: goal.inArabicDigits,
  );
}
