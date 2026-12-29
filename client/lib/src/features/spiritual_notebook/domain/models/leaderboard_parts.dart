import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'leaderboard_parts.freezed.dart';
part 'leaderboard_parts.g.dart';

@coreModel
@coreFromJson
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
