// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'reaching_group_rule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReachingGroupRule _$ReachingGroupRuleFromJson(Map json) => ReachingGroupRule(
  id: json['id'] as String? ?? '',
  mode:
      $enumDecodeNullable(
        _$GroupRuleModeEnumMap,
        json['mode'],
        unknownValue: GroupRuleMode.add,
      ) ??
      GroupRuleMode.add,
  cohortName: json['cohort_name'] as String? ?? '',
  startsOn: json['starts_on'] as String? ?? '',
  endsOn: json['ends_on'] as String?,
);

const _$GroupRuleModeEnumMap = {
  GroupRuleMode.add: 'add',
  GroupRuleMode.replace: 'replace',
};
