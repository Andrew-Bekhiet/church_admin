// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'seen_question.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SeenQuestion _$SeenQuestionFromJson(Map json) => SeenQuestion(
  text: json['question'] as String? ?? '',
  visibility:
      $enumDecodeNullable(
        _$AnswerVisibilityEnumMap,
        json['visibility'],
        unknownValue: AnswerVisibility.private,
      ) ??
      AnswerVisibility.private,
);

Map<String, dynamic> _$SeenQuestionToJson(SeenQuestion instance) =>
    <String, dynamic>{
      'question': instance.text,
      'visibility': _$AnswerVisibilityEnumMap[instance.visibility]!,
    };

const _$AnswerVisibilityEnumMap = {
  AnswerVisibility.private: 'private',
  AnswerVisibility.shared: 'shared',
};
