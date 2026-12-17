// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'leaderboard_parts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LeaderboardParts _$LeaderboardPartsFromJson(Map json) => LeaderboardParts(
  itemsDone: (json['items_done'] as num?)?.toInt() ?? 0,
  itemsPoints: (json['items_points'] as num?)?.toInt() ?? 0,
  completeDays: (json['complete_days'] as num?)?.toInt() ?? 0,
  completeDaysPoints: (json['complete_days_points'] as num?)?.toInt() ?? 0,
  books: (json['books'] as num?)?.toInt() ?? 0,
  booksPoints: (json['books_points'] as num?)?.toInt() ?? 0,
);
