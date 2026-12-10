// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'follower_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FollowerView _$FollowerViewFromJson(Map json) => FollowerView(
  name: json['name'] as String? ?? '',
  role:
      $enumDecodeNullable(
        _$FollowerRoleEnumMap,
        json['role'],
        unknownValue: FollowerRole.servant,
      ) ??
      FollowerRole.servant,
  permissions:
      (FollowerView._knownPermissions(json, 'permissions') as List<dynamic>?)
          ?.map((e) => $enumDecode(_$CoreServantPermissionEnumMap, e))
          .toList() ??
      [],
  lastViewedAt: CoreJson.time(json['last_viewed_at']),
);

const _$FollowerRoleEnumMap = {
  FollowerRole.priest: 'priest',
  FollowerRole.serviceLeader: 'service_leader',
  FollowerRole.servant: 'servant',
};

const _$CoreServantPermissionEnumMap = {
  CoreServantPermission.view: 'view',
  CoreServantPermission.setRule: 'set_rule',
  CoreServantPermission.followServants: 'follow_servants',
};
