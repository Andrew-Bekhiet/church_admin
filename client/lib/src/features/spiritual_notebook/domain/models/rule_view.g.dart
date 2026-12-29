// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'rule_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RuleView _$RuleViewFromJson(Map json) => RuleView(
  source:
      $enumDecodeNullable(
        _$RuleSourceEnumMap,
        json['source'],
        unknownValue: RuleSource.program,
      ) ??
      RuleSource.program,
  setByKind: RuleView._inSetBy(json, 'kind') as String? ?? 'program',
  weekdays:
      (CoreJson.objects(json, 'weekdays') as List<dynamic>?)
          ?.map(
            (e) => RuleWeekday.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList() ??
      [],
  offeredItems:
      (CoreJson.objects(json, 'offered_items') as List<dynamic>?)
          ?.map((e) => RuleItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList() ??
      [],
  groupRules:
      (CoreJson.objects(json, 'group_rules') as List<dynamic>?)
          ?.map(
            (e) =>
                ReachingGroupRule.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList() ??
      [],
  ownItemsWeekdays:
      (CoreJson.objects(json, 'own_weekdays') as List<dynamic>?)
          ?.map(
            (e) => RuleWeekday.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList() ??
      [],
  setByName: RuleView._inSetBy(json, 'name') as String?,
  effectiveDate: json['effective_date'] as String?,
  upcoming: CoreJson.objectOrNull(json, 'upcoming') == null
      ? null
      : RuleView.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'upcoming') as Map,
          ),
        ),
  fullRuleSource: CoreJson.objectOrNull(json, 'full_rule_source') == null
      ? null
      : ItemSource.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'full_rule_source') as Map,
          ),
        ),
);

const _$RuleSourceEnumMap = {
  RuleSource.program: 'program',
  RuleSource.personal: 'personal',
  RuleSource.cohort: 'cohort',
  RuleSource.own: 'own',
};
