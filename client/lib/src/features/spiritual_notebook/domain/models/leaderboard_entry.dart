import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'leaderboard_entry.freezed.dart';
part 'leaderboard_entry.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class LeaderboardEntry with _$LeaderboardEntry {
  @JsonKey(defaultValue: 0)
  final int rank;

  @JsonKey(defaultValue: '')
  final String name;

  @JsonKey(defaultValue: 0)
  final int points;

  @JsonKey(defaultValue: false)
  final bool me;

  @JsonKey(readValue: CoreJson.object)
  final LeaderboardParts parts;

  final String? personRef;

  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.points,
    required this.me,
    required this.parts,
    this.personRef,
  });

  factory LeaderboardEntry.fromJson(Json json) =>
      _$LeaderboardEntryFromJson(json);
}
