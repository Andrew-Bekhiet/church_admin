import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_period.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_rules.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'leaderboard_data.freezed.dart';
part 'leaderboard_data.g.dart';

@coreModel
@coreFromJson
class LeaderboardData with _$LeaderboardData {
  // The numbers at [key], skipping anything else in it.
  static Object? _numbers(Map<dynamic, dynamic> json, String key) =>
      CoreJson.list(json, key)?.whereType<num>().toList();

  final int? studyYear;

  /// A period this version does not know is the year.
  @JsonKey(
    defaultValue: LeaderboardPeriod.year,
    unknownEnumValue: LeaderboardPeriod.year,
  )
  final LeaderboardPeriod period;

  final String? from;
  final String? to;

  @JsonKey(readValue: _numbers, defaultValue: <int>[])
  final List<int> studyYears;

  @JsonKey(readValue: CoreJson.objectOrNull)
  final LeaderboardRules? rules;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <LeaderboardEntry>[])
  final List<LeaderboardEntry> items;

  const LeaderboardData({
    required this.period,
    required this.studyYears,
    required this.items,
    this.studyYear,
    this.from,
    this.to,
    this.rules,
  });

  factory LeaderboardData.fromJson(Json json) =>
      _$LeaderboardDataFromJson(json);
}
