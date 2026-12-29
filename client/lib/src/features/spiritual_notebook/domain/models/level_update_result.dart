import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'level_update_result.freezed.dart';
part 'level_update_result.g.dart';

@coreModel
@coreFromJson
class LevelUpdateResult with _$LevelUpdateResult {
  @JsonKey(defaultValue: 1)
  final int level;

  @JsonKey(defaultValue: 1)
  final int part;

  @JsonKey(defaultValue: '')
  final String levelSince;

  @JsonKey(defaultValue: 0)
  final int completeDays;

  @JsonKey(defaultValue: 120)
  final int daysNeeded;

  const LevelUpdateResult({
    required this.level,
    required this.part,
    required this.levelSince,
    required this.completeDays,
    required this.daysNeeded,
  });

  factory LevelUpdateResult.fromJson(Json json) =>
      _$LevelUpdateResultFromJson(json);
}
