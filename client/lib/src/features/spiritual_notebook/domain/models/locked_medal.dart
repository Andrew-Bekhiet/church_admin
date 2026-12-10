import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'locked_medal.freezed.dart';
part 'locked_medal.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class LockedMedal with _$LockedMedal {
  /// [key] of the medal's `condition`.
  static Object? _inCondition(Map<dynamic, dynamic> json, String key) =>
      CoreJson.object(json, 'condition')[key];

  @JsonKey(defaultValue: '')
  final String key;

  @JsonKey(defaultValue: '')
  final String category;

  @JsonKey(defaultValue: 'bronze')
  final String grade;

  @JsonKey(name: 'type', readValue: _inCondition)
  final String? conditionType;

  @JsonKey(name: 'at_least', readValue: _inCondition)
  final int? conditionAtLeast;

  @JsonKey(readValue: CoreJson.objectOrNull)
  final MedalProgress? progress;

  /// Its name and how it is earned, looked up by [key].
  CoreMedal get definition => CoreMedal.of(key);

  const LockedMedal({
    required this.key,
    required this.category,
    required this.grade,
    this.conditionType,
    this.conditionAtLeast,
    this.progress,
  });

  factory LockedMedal.fromJson(Json json) => _$LockedMedalFromJson(json);
}
