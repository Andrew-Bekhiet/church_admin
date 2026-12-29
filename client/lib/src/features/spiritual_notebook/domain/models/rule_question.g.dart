// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'rule_question.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RuleQuestion _$RuleQuestionFromJson(Map json) => RuleQuestion(
  text: json['text'] as String? ?? '',
  answerKind:
      $enumDecodeNullable(
        _$AnswerKindEnumMap,
        json['answer_kind'],
        unknownValue: AnswerKind.text,
      ) ??
      AnswerKind.text,
  visibility:
      $enumDecodeNullable(
        _$AnswerVisibilityEnumMap,
        json['visibility'],
        unknownValue: AnswerVisibility.private,
      ) ??
      AnswerVisibility.private,
  countsInPoints: json['counts_in_points'] as bool? ?? false,
);

const _$AnswerKindEnumMap = {
  AnswerKind.text: 'text',
  AnswerKind.verseText: 'verse_text',
};

const _$AnswerVisibilityEnumMap = {
  AnswerVisibility.private: 'private',
  AnswerVisibility.shared: 'shared',
};
