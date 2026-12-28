// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'item_source.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ItemSource _$ItemSourceFromJson(Map json) => ItemSource(
  kind:
      $enumDecodeNullable(
        _$RuleSourceEnumMap,
        json['kind'],
        unknownValue: RuleSource.program,
      ) ??
      RuleSource.program,
  cohortId: json['cohort_id'] as String?,
  cohortName: json['cohort_name'] as String?,
  ruleId: json['rule_id'] as String?,
  setByName: json['set_by_name'] as String?,
);

const _$RuleSourceEnumMap = {
  RuleSource.program: 'program',
  RuleSource.personal: 'personal',
  RuleSource.cohort: 'cohort',
  RuleSource.own: 'own',
};
