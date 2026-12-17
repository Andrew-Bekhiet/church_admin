// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'leaderboard_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LeaderboardData _$LeaderboardDataFromJson(Map json) => LeaderboardData(
  period:
      $enumDecodeNullable(
        _$LeaderboardPeriodEnumMap,
        json['period'],
        unknownValue: LeaderboardPeriod.year,
      ) ??
      LeaderboardPeriod.year,
  studyYears:
      (LeaderboardData._numbers(json, 'study_years') as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      [],
  items:
      (CoreJson.objects(json, 'items') as List<dynamic>?)
          ?.map(
            (e) =>
                LeaderboardEntry.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList() ??
      [],
  studyYear: (json['study_year'] as num?)?.toInt(),
  from: json['from'] as String?,
  to: json['to'] as String?,
  rules: CoreJson.objectOrNull(json, 'rules') == null
      ? null
      : LeaderboardRules.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'rules') as Map,
          ),
        ),
);

const _$LeaderboardPeriodEnumMap = {
  LeaderboardPeriod.year: 'year',
  LeaderboardPeriod.month: 'month',
};
