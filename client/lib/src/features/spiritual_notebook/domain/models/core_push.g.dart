// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'core_push.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CorePush _$CorePushFromJson(Map json) => CorePush(
  code: $enumDecodeNullable(
    _$CorePushCodeEnumMap,
    json['code'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  coreCohortId: CorePush._inParams(json, 'cohort_id') as String?,
  profileId: CorePush._inParams(json, 'profile_id') as String?,
  inboxItemId: CorePush._inParams(json, 'inbox_item_id') as String?,
);

const _$CorePushCodeEnumMap = {
  CorePushCode.followUp: 'coreFollowUp',
  CorePushCode.linkRequest: 'coreLinkRequest',
  CorePushCode.editRequest: 'coreEditRequest',
  CorePushCode.levelUp: 'coreLevelUp',
  CorePushCode.medal: 'coreMedal',
  CorePushCode.ruleChanged: 'coreRuleChanged',
  CorePushCode.notification: 'coreNotification',
};
