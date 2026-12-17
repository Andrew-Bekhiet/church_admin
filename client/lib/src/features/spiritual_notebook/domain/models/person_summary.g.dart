// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'person_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PersonSummary _$PersonSummaryFromJson(Map json) => PersonSummary(
  personRef: json['person_ref'] as String? ?? '',
  linked: json['linked'] as bool? ?? false,
  needsEncouragement: json['needs_encouragement'] as bool? ?? false,
  stage: json['stage'] as String?,
  level: (json['level'] as num?)?.toInt(),
  part: (json['part'] as num?)?.toInt(),
  streak: (json['streak'] as num?)?.toInt(),
  longestStreak: (json['longest_streak'] as num?)?.toInt(),
  tree: CoreJson.objectOrNull(json, 'tree') == null
      ? null
      : TreeSnapshot.fromJson(
          Map<String, dynamic>.from(CoreJson.objectOrNull(json, 'tree') as Map),
        ),
  completeDaysLast7: (json['complete_days_7d'] as num?)?.toInt(),
  recentMonthCompleteDays: (json['complete_days_30d'] as num?)?.toInt(),
  medals: (json['medals'] as num?)?.toInt(),
  lastConfession: json['last_confession'] as String?,
  lastCommunion: json['last_communion'] as String?,
  contact: CoreJson.objectOrNull(json, 'contact') == null
      ? null
      : PersonContact.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'contact') as Map,
          ),
        ),
);
