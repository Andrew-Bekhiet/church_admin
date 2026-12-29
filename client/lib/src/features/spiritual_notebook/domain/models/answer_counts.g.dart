// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'answer_counts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnswerCounts _$AnswerCountsFromJson(Map json) => AnswerCounts(
  answered: (json['answered'] as num?)?.toInt() ?? 0,
  shared: (json['shared'] as num?)?.toInt() ?? 0,
  notYet: (json['not_yet'] as num?)?.toInt() ?? 0,
);
