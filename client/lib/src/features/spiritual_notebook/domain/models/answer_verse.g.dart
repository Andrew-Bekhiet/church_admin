// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'answer_verse.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnswerVerse _$AnswerVerseFromJson(Map json) => AnswerVerse(
  book: json['book'] as String? ?? '',
  bookName: json['book_name'] as String? ?? '',
  chapter: (json['chapter'] as num?)?.toInt() ?? 1,
  verse: (json['verse'] as num?)?.toInt() ?? 1,
);
