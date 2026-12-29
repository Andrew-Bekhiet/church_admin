// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'day_answer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DayAnswer _$DayAnswerFromJson(Map json) => DayAnswer(
  text: json['text'] as String? ?? '',
  visibility:
      $enumDecodeNullable(
        _$AnswerVisibilityEnumMap,
        json['visibility'],
        unknownValue: AnswerVisibility.private,
      ) ??
      AnswerVisibility.private,
  verse: CoreJson.objectOrNull(json, 'verse') == null
      ? null
      : AnswerVerse.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'verse') as Map,
          ),
        ),
  questionText: json['question_text'] as String?,
);

const _$AnswerVisibilityEnumMap = {
  AnswerVisibility.private: 'private',
  AnswerVisibility.shared: 'shared',
};
