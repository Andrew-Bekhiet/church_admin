// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'program_levels_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProgramLevelsDef _$ProgramLevelsDefFromJson(Map json) => ProgramLevelsDef(
  count: (json['count'] as num?)?.toInt() ?? 8,
  partsPerLevel: (json['parts_per_level'] as num?)?.toInt() ?? 3,
  daysPerPart: (json['days_per_part'] as num?)?.toInt() ?? 120,
  names:
      (CoreJson.list(json, 'names') as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      [],
);
