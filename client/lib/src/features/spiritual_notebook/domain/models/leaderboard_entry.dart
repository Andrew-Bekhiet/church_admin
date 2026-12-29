import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_parts.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'leaderboard_entry.freezed.dart';
part 'leaderboard_entry.g.dart';

@coreModel
@coreFromJson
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
