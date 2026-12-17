// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'program_item_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProgramItemDef _$ProgramItemDefFromJson(Map json) => ProgramItemDef(
  key: json['key'] as String? ?? '',
  type:
      $enumDecodeNullable(
        _$CoreItemTypeEnumMap,
        json['type'],
        unknownValue: CoreItemType.count,
      ) ??
      CoreItemType.check,
  target: (json['target'] as num?)?.toInt() ?? 1,
  core: json['core'] as bool? ?? false,
  reminderTime: json['reminder_time'] as String?,
  calendar: json['calendar'] as String?,
);

const _$CoreItemTypeEnumMap = {
  CoreItemType.check: 'check',
  CoreItemType.count: 'count',
};
