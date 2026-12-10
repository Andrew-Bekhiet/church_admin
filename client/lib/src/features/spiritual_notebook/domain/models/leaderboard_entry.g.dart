// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'leaderboard_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LeaderboardEntry _$LeaderboardEntryFromJson(Map json) => LeaderboardEntry(
  rank: (json['rank'] as num?)?.toInt() ?? 0,
  name: json['name'] as String? ?? '',
  points: (json['points'] as num?)?.toInt() ?? 0,
  me: json['me'] as bool? ?? false,
  parts: LeaderboardParts.fromJson(
    Map<String, dynamic>.from(CoreJson.object(json, 'parts') as Map),
  ),
  personRef: json['person_ref'] as String?,
);
