import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'earned_medal.freezed.dart';
part 'earned_medal.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class EarnedMedal with _$EarnedMedal {
  @JsonKey(defaultValue: '')
  final String key;

  @JsonKey(defaultValue: '')
  final String category;

  @JsonKey(defaultValue: 'bronze')
  final String grade;

  @JsonKey(defaultValue: '')
  final String awardedOn;

  /// Its name and how it is earned, looked up by [key].
  CoreMedal get definition => CoreMedal.of(key);

  const EarnedMedal({
    required this.key,
    required this.category,
    required this.grade,
    required this.awardedOn,
  });

  factory EarnedMedal.fromJson(Json json) => _$EarnedMedalFromJson(json);
}
