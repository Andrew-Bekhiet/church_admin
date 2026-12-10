// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'library_book.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LibraryBook _$LibraryBookFromJson(Map json) => LibraryBook(
  id: json['id'] as String? ?? '',
  title: json['title'] as String? ?? '',
  driveUrl: json['drive_url'] as String? ?? '',
  stages:
      (CoreJson.list(json, 'stages') as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      [],
  openedCount: (json['opened_count'] as num?)?.toInt() ?? 0,
  finishedCount: (json['finished_count'] as num?)?.toInt() ?? 0,
  author: json['author'] as String?,
  category: json['category'] as String?,
  pages: (json['pages'] as num?)?.toInt(),
  note: json['note'] as String?,
  driveFileId: json['drive_file_id'] as String?,
  addedAt: CoreJson.time(json['added_at']),
  notifyText: json['notify_text'] as String?,
);
