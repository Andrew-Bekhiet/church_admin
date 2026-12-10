import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_streak_def.freezed.dart';
part 'program_streak_def.g.dart';

/// The program's `streak`: which items keep the streak alive, and the
/// streak lengths that are celebrated.
@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class ProgramStreakDef with _$ProgramStreakDef {
  /// [key] of the streak's `milestones`.
  static Object? _inMilestones(Map<dynamic, dynamic> json, String key) =>
      CoreJson.object(json, 'milestones')[key];

  /// The numbers in [key] of the streak's `milestones`, smallest first.
  static Object? _sortedMilestones(Map<dynamic, dynamic> json, String key) =>
      CoreJson.list(
        CoreJson.object(json, 'milestones'),
        key,
      )?.whereType<num>().sorted((a, b) => a.compareTo(b));

  /// Items that count for the streak, by key.
  @JsonKey(readValue: CoreJson.list, defaultValue: <String>[])
  final List<String> countedItems;

  /// The first milestones, in days, smallest first.
  @JsonKey(name: 'first', readValue: _sortedMilestones, defaultValue: <int>[])
  final List<int> firstMilestones;

  /// After the last of [firstMilestones], one milestone every this many days;
  /// 0 for none.
  @JsonKey(name: 'every', readValue: _inMilestones, defaultValue: 0)
  final int milestoneEvery;

  const ProgramStreakDef({
    required this.countedItems,
    required this.firstMilestones,
    required this.milestoneEvery,
  });

  factory ProgramStreakDef.fromJson(Json json) =>
      _$ProgramStreakDefFromJson(json);

  /// The next streak length to celebrate after [streak] days, or null when
  /// the program celebrates none.
  int? nextMilestoneAfter(int streak) {
    final next = firstMilestones.firstWhereOrNull((days) => days > streak);
    if (next != null) return next;
    if (milestoneEvery <= 0) return null;

    final last = firstMilestones.lastOrNull ?? 0;
    final stepsPast = (streak - last) ~/ milestoneEvery + 1;

    return last + stepsPast * milestoneEvery;
  }
}
