// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'program_tree_stage_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProgramTreeStageDef _$ProgramTreeStageDefFromJson(Map json) =>
    ProgramTreeStageDef(
      stage: (json['stage'] as num?)?.toInt() ?? 1,
      name: json['name'] as String? ?? 'seed',
      part: (json['part'] as num?)?.toInt() ?? 1,
      parts: (json['parts'] as num?)?.toInt() ?? 1,
      fromCompleteDays: (json['from_complete_days'] as num?)?.toInt() ?? 1,
      enduresDays: (json['endures_days'] as num?)?.toInt() ?? 7,
    );
