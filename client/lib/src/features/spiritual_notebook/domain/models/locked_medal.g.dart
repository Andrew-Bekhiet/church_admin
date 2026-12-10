// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'locked_medal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LockedMedal _$LockedMedalFromJson(Map json) => LockedMedal(
  key: json['key'] as String? ?? '',
  category: json['category'] as String? ?? '',
  grade: json['grade'] as String? ?? 'bronze',
  conditionType: LockedMedal._inCondition(json, 'type') as String?,
  conditionAtLeast: (LockedMedal._inCondition(json, 'at_least') as num?)
      ?.toInt(),
  progress: CoreJson.objectOrNull(json, 'progress') == null
      ? null
      : MedalProgress.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'progress') as Map,
          ),
        ),
);
