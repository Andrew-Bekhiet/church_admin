// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'standing_question.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StandingQuestion _$StandingQuestionFromJson(Map json) => StandingQuestion(
  key: json['key'] as String? ?? '',
  text: json['text'] as String? ?? '',
  answerKind:
      $enumDecodeNullable(
        _$AnswerKindEnumMap,
        json['answer_kind'],
        unknownValue: AnswerKind.text,
      ) ??
      AnswerKind.text,
);

const _$AnswerKindEnumMap = {
  AnswerKind.text: 'text',
  AnswerKind.verseText: 'verse_text',
};
