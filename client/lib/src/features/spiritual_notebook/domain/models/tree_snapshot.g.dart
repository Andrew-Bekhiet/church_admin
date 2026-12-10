// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'tree_snapshot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TreeSnapshot _$TreeSnapshotFromJson(Map json) => TreeSnapshot(
  stage: (json['stage'] as num?)?.toInt() ?? 0,
  daysOnTree: (json['days_on_tree'] as num?)?.toInt() ?? 0,
  thirst: TreeThirst.fromJson(
    Map<String, dynamic>.from(TreeSnapshot._thirst(json, 'thirst') as Map),
  ),
  thirsty: json['thirsty'] as bool? ?? false,
  dead: json['dead'] as bool? ?? false,
  shape: json['shape'] as String?,
  shapePart: (json['shape_part'] as num?)?.toInt(),
  shapeParts: (json['shape_parts'] as num?)?.toInt(),
  enduresDays: (json['endures_days'] as num?)?.toInt(),
  nextStageFrom: (json['next_stage_from'] as num?)?.toInt(),
  plantedOn: json['planted_on'] as String?,
);
