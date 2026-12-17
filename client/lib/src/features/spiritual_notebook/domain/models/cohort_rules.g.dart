// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'cohort_rules.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CohortRules _$CohortRulesFromJson(Map json) => CohortRules(
  rules:
      (CoreJson.objects(json, 'items') as List<dynamic>?)
          ?.map((e) => GroupRule.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList() ??
      [],
  offered:
      (CoreJson.objects(json, 'offered') as List<dynamic>?)
          ?.map((e) => RuleItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList() ??
      [],
);
