// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'notification_pref.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationPref _$NotificationPrefFromJson(Map json) => NotificationPref(
  kind: json['kind'] as String? ?? '',
  enabled: json['enabled'] as bool? ?? false,
  time: json['time'] as String?,
);

Map<String, dynamic> _$NotificationPrefToJson(NotificationPref instance) =>
    <String, dynamic>{
      'kind': instance.kind,
      'enabled': instance.enabled,
      'time': ?instance.time,
    };
