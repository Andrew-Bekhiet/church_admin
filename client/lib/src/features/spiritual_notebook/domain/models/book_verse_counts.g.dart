// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'book_verse_counts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookVerseCounts _$BookVerseCountsFromJson(Map json) => BookVerseCounts(
  code: json['code'] as String? ?? '',
  verseCounts:
      (CoreJson.list(json, 'verse_counts') as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      [],
);
