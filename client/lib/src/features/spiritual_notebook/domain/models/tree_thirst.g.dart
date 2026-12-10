// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'tree_thirst.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TreeThirst _$TreeThirstFromJson(Map json) => TreeThirst(
  level: (json['level'] as num?)?.toInt() ?? 0,
  state:
      $enumDecodeNullable(
        _$TreeThirstStateEnumMap,
        json['state'],
        unknownValue: TreeThirstState.none,
      ) ??
      TreeThirstState.none,
  hours: (json['hours'] as num?)?.toInt(),
  since: CoreJson.time(json['since']),
  diesAt: CoreJson.time(json['dies_at']),
);

const _$TreeThirstStateEnumMap = {
  TreeThirstState.none: 'none',
  TreeThirstState.watered: 'watered',
  TreeThirstState.thirsty: 'thirsty',
  TreeThirstState.wilting: 'wilting',
  TreeThirstState.lastDay: 'last_day',
  TreeThirstState.dead: 'dead',
};
