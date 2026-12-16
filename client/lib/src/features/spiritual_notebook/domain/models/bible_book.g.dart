// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'bible_book.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BibleBook _$BibleBookFromJson(Map json) => BibleBook(
  code: json['code'] as String? ?? '',
  name: json['name'] as String? ?? '',
  chapters: (json['chapters'] as num?)?.toInt() ?? 1,
  testament:
      $enumDecodeNullable(
        _$BibleTestamentEnumMap,
        json['testament'],
        unknownValue: BibleTestament.oldTestament,
      ) ??
      BibleTestament.oldTestament,
);

const _$BibleTestamentEnumMap = {
  BibleTestament.oldTestament: 'old',
  BibleTestament.newTestament: 'new',
};
