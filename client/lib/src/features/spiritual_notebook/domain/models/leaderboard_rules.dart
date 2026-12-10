import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'leaderboard_rules.freezed.dart';
part 'leaderboard_rules.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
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
