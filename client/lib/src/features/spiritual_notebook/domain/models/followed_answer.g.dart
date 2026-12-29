// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'followed_answer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FollowedAnswer _$FollowedAnswerFromJson(Map json) => FollowedAnswer(
  personRef: json['person_ref'] as String? ?? '',
  day: json['day'] as String? ?? '',
  itemKey: json['item_key'] as String? ?? '',
  questionText: json['question_text'] as String? ?? '',
  isShared: json['shared'] as bool? ?? false,
  displayName: json['display_name'] as String?,
  text: json['text'] as String?,
  verse: CoreJson.objectOrNull(json, 'verse') == null
      ? null
      : AnswerVerse.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'verse') as Map,
          ),
        ),
);
