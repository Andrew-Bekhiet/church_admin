// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'group_rule_version.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GroupRuleVersion _$GroupRuleVersionFromJson(Map json) => GroupRuleVersion(
  effectiveDate: json['effective_date'] as String? ?? '',
  weekdays:
      (CoreJson.objects(json, 'weekdays') as List<dynamic>?)
          ?.map(
            (e) => RuleWeekday.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList() ??
      [],
  mode: $enumDecodeNullable(
    _$GroupRuleModeEnumMap,
    json['mode'],
    unknownValue: GroupRuleMode.add,
  ),
  setByName: json['set_by_name'] as String?,
);

const _$GroupRuleModeEnumMap = {
  GroupRuleMode.add: 'add',
  GroupRuleMode.replace: 'replace',
};
