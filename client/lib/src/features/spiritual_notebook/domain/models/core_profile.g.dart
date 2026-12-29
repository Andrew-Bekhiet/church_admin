// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'core_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CoreProfile _$CoreProfileFromJson(Map json) => CoreProfile(
  id: json['id'] as String? ?? '',
  displayName: json['display_name'] as String? ?? '',
  role:
      $enumDecodeNullable(
        _$CoreProfileRoleEnumMap,
        json['role'],
        unknownValue: CoreProfileRole.self,
      ) ??
      CoreProfileRole.self,
  features:
      (CoreProfile._knownFeatures(json, 'features') as List<dynamic>?)
          ?.map((e) => $enumDecode(_$CoreFeatureEnumMap, e))
          .toSet() ??
      {},
  pinProtected: json['pin_protected'] as bool? ?? false,
  stage: json['stage'] as String?,
  programId: json['program_id'] as String?,
);

const _$CoreProfileRoleEnumMap = {
  CoreProfileRole.self: 'self',
  CoreProfileRole.guardian: 'guardian',
};

const _$CoreFeatureEnumMap = {
  CoreFeature.notebook: 'notebook',
  CoreFeature.library: 'library',
  CoreFeature.ruleQuestions: 'rule_questions',
  CoreFeature.ownRule: 'own_rule',
  CoreFeature.ruleVerses: 'rule_verses',
};
