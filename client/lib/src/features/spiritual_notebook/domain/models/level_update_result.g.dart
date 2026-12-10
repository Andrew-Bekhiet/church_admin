// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'level_update_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LevelUpdateResult _$LevelUpdateResultFromJson(Map json) => LevelUpdateResult(
  level: (json['level'] as num?)?.toInt() ?? 1,
  part: (json['part'] as num?)?.toInt() ?? 1,
  levelSince: json['level_since'] as String? ?? '',
  completeDays: (json['complete_days'] as num?)?.toInt() ?? 0,
  daysNeeded: (json['days_needed'] as num?)?.toInt() ?? 120,
);
