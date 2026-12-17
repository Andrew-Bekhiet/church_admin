// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'group_rule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GroupRule _$GroupRuleFromJson(Map json) => GroupRule(
  id: json['id'] as String? ?? '',
  cohortId: json['cohort_id'] as String? ?? '',
  cohortName: json['cohort_name'] as String? ?? '',
  audiences:
      (GroupRule._knownAudiences(json, 'audiences') as List<dynamic>?)
          ?.map((e) => $enumDecode(_$GroupAudienceEnumMap, e))
          .toList() ??
      [],
  mode:
      $enumDecodeNullable(
        _$GroupRuleModeEnumMap,
        json['mode'],
        unknownValue: GroupRuleMode.add,
      ) ??
      GroupRuleMode.add,
  startsOn: json['starts_on'] as String? ?? '',
  canEdit: json['can_edit'] as bool? ?? false,
  reaches: (json['reaches'] as num?)?.toInt() ?? 0,
  current: GroupRuleVersion.fromJson(
    Map<String, dynamic>.from(CoreJson.object(json, 'current') as Map),
  ),
  endsOn: json['ends_on'] as String?,
  setByName: json['set_by_name'] as String?,
  next: CoreJson.objectOrNull(json, 'next') == null
      ? null
      : GroupRuleVersion.fromJson(
          Map<String, dynamic>.from(CoreJson.objectOrNull(json, 'next') as Map),
        ),
);

const _$GroupAudienceEnumMap = {
  GroupAudience.members: 'members',
  GroupAudience.servants: 'servants',
};

const _$GroupRuleModeEnumMap = {
  GroupRuleMode.add: 'add',
  GroupRuleMode.replace: 'replace',
};
