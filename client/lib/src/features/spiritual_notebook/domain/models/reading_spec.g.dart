// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'reading_spec.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReadingSpec _$ReadingSpecFromJson(Map json) => ReadingSpec(
  book: json['book'] as String? ?? '',
  fromChapter: (json['from_chapter'] as num?)?.toInt() ?? 1,
  toChapter: (json['to_chapter'] as num?)?.toInt() ?? 1,
  bookName: json['book_name'] as String?,
  startDate: json['start_date'] as String?,
);

Map<String, dynamic> _$ReadingSpecToJson(ReadingSpec instance) =>
    <String, dynamic>{
      'book': instance.book,
      'from_chapter': instance.fromChapter,
      'to_chapter': instance.toChapter,
      'start_date': ?instance.startDate,
    };
