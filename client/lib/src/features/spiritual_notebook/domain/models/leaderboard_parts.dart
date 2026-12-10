import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'leaderboard_parts.freezed.dart';
part 'leaderboard_parts.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class LeaderboardParts with _$LeaderboardParts {
  @JsonKey(defaultValue: 0)
  final int itemsDone;

  @JsonKey(defaultValue: 0)
  final int itemsPoints;

  @JsonKey(defaultValue: 0)
  final int completeDays;

  @JsonKey(defaultValue: 0)
  final int completeDaysPoints;

  @JsonKey(defaultValue: 0)
  final int books;

  @JsonKey(defaultValue: 0)
  final int booksPoints;

  const LeaderboardParts({
    required this.itemsDone,
    required this.itemsPoints,
    required this.completeDays,
    required this.completeDaysPoints,
    required this.books,
    required this.booksPoints,
  });

  factory LeaderboardParts.fromJson(Json json) =>
      _$LeaderboardPartsFromJson(json);
}
