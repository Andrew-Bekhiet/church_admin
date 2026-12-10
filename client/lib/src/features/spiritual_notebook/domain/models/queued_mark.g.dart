// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'queued_mark.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QueuedMark _$QueuedMarkFromJson(Map json) => QueuedMark(
  opId: json['op_id'] as String? ?? '',
  profileId: json['profile_id'] as String? ?? '',
  day: json['day'] as String? ?? '',
  item: json['item'] as String? ?? '',
  value: (json['value'] as num?)?.toInt() ?? 0,
  createdAt: QueuedMark._timeOrEpoch(json['created_at']),
);

Map<String, dynamic> _$QueuedMarkToJson(QueuedMark instance) =>
    <String, dynamic>{
      'op_id': instance.opId,
      'profile_id': instance.profileId,
      'day': instance.day,
      'item': instance.item,
      'value': instance.value,
      'created_at': QueuedMark._utcTime(instance.createdAt),
    };
