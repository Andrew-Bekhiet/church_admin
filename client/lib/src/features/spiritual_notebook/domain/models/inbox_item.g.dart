// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'inbox_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InboxItem _$InboxItemFromJson(Map json) => InboxItem(
  id: json['id'] as String? ?? '',
  kind: json['kind'] as String? ?? '',
  title: json['title'] as String? ?? '',
  body: json['body'] as String? ?? '',
  data: Map<String, dynamic>.from(CoreJson.object(json, 'data') as Map),
  createdAt: CoreJson.time(json['created_at']),
  readAt: CoreJson.time(json['read_at']),
);
