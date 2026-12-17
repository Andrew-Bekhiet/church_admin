// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'core_cohort.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CoreCohort _$CoreCohortFromJson(Map json) => CoreCohort(
  id: json['id'] as String? ?? '',
  ref: json['ref'] as String? ?? '',
  name: json['name'] as String? ?? '',
  kind:
      $enumDecodeNullable(
        _$CoreCohortKindEnumMap,
        json['kind'],
        unknownValue: CoreCohortKind.classCohort,
      ) ??
      CoreCohortKind.classCohort,
  deleted: json['deleted'] as bool? ?? false,
  canSetRule: json['can_set_rule'] as bool? ?? false,
  canSetServantsRule: json['can_set_servants_rule'] as bool? ?? false,
  parentRef: json['parent_ref'] as String?,
  studyYear: (json['study_year'] as num?)?.toInt(),
  updatedAt: CoreJson.time(json['updated_at']),
);

const _$CoreCohortKindEnumMap = {
  CoreCohortKind.service: 'service',
  CoreCohortKind.classCohort: 'class',
  CoreCohortKind.group: 'group',
  CoreCohortKind.servants: 'servants',
};
