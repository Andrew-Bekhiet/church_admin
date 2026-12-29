// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'rule_verses.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SplitVerses _$SplitVersesFromJson(Map json) => SplitVerses(
  book: json['book'] as String? ?? '',
  chapter: (json['chapter'] as num?)?.toInt() ?? 1,
  perDay: (json['per_day'] as num?)?.toInt() ?? 1,
  bookName: json['book_name'] as String?,
  startDate: json['start_date'] as String?,
  message: json['message'] as String?,
  remindAt: json['remind_at'] as String?,
  lastDay: json['last_day'] as String?,
);

Map<String, dynamic> _$SplitVersesToJson(SplitVerses instance) =>
    <String, dynamic>{
      'book': instance.book,
      'chapter': instance.chapter,
      'per_day': instance.perDay,
      'start_date': ?instance.startDate,
      'message': ?instance.message,
      'remind_at': instance.remindAt,
    };

DatedVerses _$DatedVersesFromJson(Map json) => DatedVerses(
  days:
      (json['days'] as List<dynamic>?)
          ?.map(
            (e) => DatedPassage.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList() ??
      [],
  remindAt: json['remind_at'] as String?,
  lastDay: json['last_day'] as String?,
);

Map<String, dynamic> _$DatedVersesToJson(DatedVerses instance) =>
    <String, dynamic>{'remind_at': instance.remindAt};
