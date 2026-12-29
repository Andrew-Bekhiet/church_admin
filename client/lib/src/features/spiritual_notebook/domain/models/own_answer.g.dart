// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'own_answer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OwnAnswer _$OwnAnswerFromJson(Map json) => OwnAnswer(
  day: json['day'] as String? ?? '',
  itemKey: json['item_key'] as String? ?? '',
  questionText: json['question_text'] as String? ?? '',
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
);

const _$AnswerVisibilityEnumMap = {
  AnswerVisibility.private: 'private',
  AnswerVisibility.shared: 'shared',
};
