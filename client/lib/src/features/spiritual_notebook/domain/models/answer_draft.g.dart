// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'answer_draft.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnswerDraft _$AnswerDraftFromJson(Map json) => AnswerDraft(
  text: json['text'] as String? ?? '',
  verse: CoreJson.objectOrNull(json, 'verse') == null
      ? null
      : AnswerVerse.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'verse') as Map,
          ),
        ),
);

Map<String, dynamic> _$AnswerDraftToJson(AnswerDraft instance) =>
    <String, dynamic>{
      'text': instance.text,
      'verse': AnswerDraft._verseJson(instance.verse),
    };
