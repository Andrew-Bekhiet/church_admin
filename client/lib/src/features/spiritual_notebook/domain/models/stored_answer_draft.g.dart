// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'stored_answer_draft.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoredAnswerDraft _$StoredAnswerDraftFromJson(Map json) => StoredAnswerDraft(
  draft: AnswerDraft.fromJson(Map<String, dynamic>.from(json['draft'] as Map)),
  seen: SeenQuestion.fromJson(
    Map<String, dynamic>.from(
      StoredAnswerDraft._objectOrEmpty(json, 'seen') as Map,
    ),
  ),
  base: CoreJson.objectOrNull(json, 'base') == null
      ? null
      : AnswerDraft.fromJson(
          Map<String, dynamic>.from(CoreJson.objectOrNull(json, 'base') as Map),
        ),
);

Map<String, dynamic> _$StoredAnswerDraftToJson(StoredAnswerDraft instance) =>
    <String, dynamic>{
      'draft': instance.draft.toJson(),
      'base': instance.base?.toJson(),
      'seen': instance.seen.toJson(),
    };
