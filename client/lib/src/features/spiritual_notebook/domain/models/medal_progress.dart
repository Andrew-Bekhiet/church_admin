import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'medal_progress.freezed.dart';
part 'medal_progress.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class MedalProgress with _$MedalProgress {
  @JsonKey(defaultValue: 0)
  final int value;

  @JsonKey(defaultValue: 0)
  final int goal;

  double get ratio => goal > 0 ? (value / goal).clamp(0.0, 1.0) : 0.0;

  /// How much is left to the goal.
  int get remaining => goal > value ? goal - value : 0;

  /// «٩ من ٣٠».
  String get inWords => '${value.inArabicDigits} من ${goal.inArabicDigits}';

  const MedalProgress({
    required this.value,
    required this.goal,
  });

  factory MedalProgress.fromJson(Json json) => _$MedalProgressFromJson(json);
}
