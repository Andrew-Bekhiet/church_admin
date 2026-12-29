// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'day_verses.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DayVerses _$DayVersesFromJson(Map json) => DayVerses(
  book: json['book'] as String? ?? '',
  chapter: (json['chapter'] as num?)?.toInt() ?? 1,
  fromVerse: (json['from_verse'] as num?)?.toInt() ?? 1,
  toVerse: (json['to_verse'] as num?)?.toInt() ?? 1,
  bookName: json['book_name'] as String?,
  message: json['message'] as String?,
);
