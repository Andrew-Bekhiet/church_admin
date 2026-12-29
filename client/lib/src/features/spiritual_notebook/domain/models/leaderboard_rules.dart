import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'leaderboard_rules.freezed.dart';
part 'leaderboard_rules.g.dart';

@coreModel
@coreFromJson
class LeaderboardRules with _$LeaderboardRules {
  @JsonKey(defaultValue: 1)
  final int mark;

  @JsonKey(defaultValue: 2)
  final int completeDay;

  @JsonKey(defaultValue: 10)
  final int finishedBook;

  const LeaderboardRules({
    required this.mark,
    required this.completeDay,
    required this.finishedBook,
  });

  factory LeaderboardRules.fromJson(Json json) =>
      _$LeaderboardRulesFromJson(json);
}
