import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'medal_progress.freezed.dart';
part 'medal_progress.g.dart';

@coreModel
@coreFromJson
class MedalProgress with _$MedalProgress {
  @JsonKey(defaultValue: 0)
  final int value;

  @JsonKey(defaultValue: 0)
  final int goal;

  double get ratio => goal > 0 ? (value / goal).clamp(0.0, 1.0) : 0.0;

  /// How much is left to the goal.
  int get remaining => goal > value ? goal - value : 0;

  /// «٩ من ٣٠».
  String get inWords => t.notebook.valueOfGoal(
    value: value.inArabicDigits,
    goal: goal.inArabicDigits,
  );

  const MedalProgress({
    required this.value,
    required this.goal,
  });

  factory MedalProgress.fromJson(Json json) => _$MedalProgressFromJson(json);
}
