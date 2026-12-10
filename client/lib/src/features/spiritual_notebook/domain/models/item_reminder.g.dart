// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'item_reminder.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ItemReminder _$ItemReminderFromJson(Map json) => ItemReminder(
  key: json['key'] as String? ?? '',
  enabled: json['enabled'] as bool? ?? false,
  time: json['time'] as String?,
  defaultTime: json['default_time'] as String?,
);

Map<String, dynamic> _$ItemReminderToJson(ItemReminder instance) =>
    <String, dynamic>{
      'key': instance.key,
      'enabled': instance.enabled,
      'time': instance.time,
    };
