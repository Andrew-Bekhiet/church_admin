// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'inbox_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InboxPage _$InboxPageFromJson(Map json) => InboxPage(
  items:
      (CoreJson.objects(json, 'items') as List<dynamic>?)
          ?.map((e) => InboxItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList() ??
      [],
  unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
  nextCursor: json['next_cursor'] as String?,
);
