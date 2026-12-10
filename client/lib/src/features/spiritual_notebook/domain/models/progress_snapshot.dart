import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'progress_snapshot.freezed.dart';
part 'progress_snapshot.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class ProgressSnapshot with _$ProgressSnapshot {
  @JsonKey(defaultValue: 0)
  final int streak;

  @JsonKey(defaultValue: 0)
  final int longestStreak;

  @JsonKey(defaultValue: 1)
  final int level;

  @JsonKey(defaultValue: 1)
  final int part;

  @JsonKey(defaultValue: 0)
  final int completeDays;

  @JsonKey(defaultValue: 120)
  final int daysNeeded;

  final int? streakMilestone;

  /// A tree that is not an object reads as no tree.
  @JsonKey(readValue: CoreJson.object)
  final TreeSnapshot tree;

  const ProgressSnapshot({
    required this.streak,
    required this.longestStreak,
    required this.level,
    required this.part,
    required this.completeDays,
    required this.daysNeeded,
    required this.tree,
    this.streakMilestone,
  });

  factory ProgressSnapshot.fromJson(Json json) =>
      _$ProgressSnapshotFromJson(json);
}
