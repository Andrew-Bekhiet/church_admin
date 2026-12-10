// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'progress_snapshot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProgressSnapshot _$ProgressSnapshotFromJson(Map json) => ProgressSnapshot(
  streak: (json['streak'] as num?)?.toInt() ?? 0,
  longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0,
  level: (json['level'] as num?)?.toInt() ?? 1,
  part: (json['part'] as num?)?.toInt() ?? 1,
  completeDays: (json['complete_days'] as num?)?.toInt() ?? 0,
  daysNeeded: (json['days_needed'] as num?)?.toInt() ?? 120,
  tree: TreeSnapshot.fromJson(
    Map<String, dynamic>.from(CoreJson.object(json, 'tree') as Map),
  ),
  streakMilestone: (json['streak_milestone'] as num?)?.toInt(),
);
