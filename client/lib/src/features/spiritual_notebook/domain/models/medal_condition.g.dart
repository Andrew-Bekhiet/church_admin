// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'medal_condition.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MedalCondition _$MedalConditionFromJson(Map json) => MedalCondition(
  type: $enumDecodeNullable(
    _$MedalConditionTypeEnumMap,
    json['type'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  atLeast: (json['at_least'] as num?)?.toInt() ?? 0,
);

const _$MedalConditionTypeEnumMap = {
  MedalConditionType.longestStreak: 'longest_streak',
  MedalConditionType.completeDays: 'complete_days',
  MedalConditionType.treeStage: 'tree_stage',
  MedalConditionType.fruits: 'fruits',
  MedalConditionType.level: 'level',
};
