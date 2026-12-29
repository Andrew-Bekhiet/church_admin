// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'dated_passage.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DatedPassage _$DatedPassageFromJson(Map json) => DatedPassage(
  date: json['date'] as String? ?? '',
  book: json['book'] as String? ?? '',
  chapter: (json['chapter'] as num?)?.toInt() ?? 1,
  fromVerse: (json['from_verse'] as num?)?.toInt() ?? 1,
  toVerse: (json['to_verse'] as num?)?.toInt() ?? 1,
  bookName: json['book_name'] as String?,
  message: json['message'] as String?,
);

Map<String, dynamic> _$DatedPassageToJson(DatedPassage instance) =>
    <String, dynamic>{
      'date': instance.date,
      'book': instance.book,
      'chapter': instance.chapter,
      'from_verse': instance.fromVerse,
      'to_verse': instance.toVerse,
      'message': ?instance.message,
    };
