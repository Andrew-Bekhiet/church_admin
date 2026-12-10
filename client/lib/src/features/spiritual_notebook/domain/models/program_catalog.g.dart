// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'program_catalog.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProgramCatalog _$ProgramCatalogFromJson(Map json) => ProgramCatalog(
  id: json['id'] as String? ?? '',
  stage: json['stage'] as String? ?? 'servant',
  skin: json['skin'] as String? ?? 'skin_servant',
  version: (json['version'] as num?)?.toInt() ?? 1,
  versionId: json['version_id'] as String? ?? '',
  items:
      (CoreJson.objects(json, 'items') as List<dynamic>?)
          ?.map(
            (e) => ProgramItemDef.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList() ??
      [],
  levels: ProgramLevelsDef.fromJson(
    Map<String, dynamic>.from(CoreJson.object(json, 'levels') as Map),
  ),
  treeStages:
      (ProgramCatalog._inTree(json, 'stages') as List<dynamic>?)
          ?.map(
            (e) => ProgramTreeStageDef.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList() ??
      [],
  streak: ProgramStreakDef.fromJson(
    Map<String, dynamic>.from(CoreJson.object(json, 'streak') as Map),
  ),
);
