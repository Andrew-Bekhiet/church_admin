// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'cohort_answers.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CohortAnswers _$CohortAnswersFromJson(Map json) => CohortAnswers(
  question: CohortQuestion.fromJson(
    Map<String, dynamic>.from(CoreJson.object(json, 'question') as Map),
  ),
  day: json['day'] as String? ?? '',
  counts: AnswerCounts.fromJson(
    Map<String, dynamic>.from(CoreJson.object(json, 'counts') as Map),
  ),
  items:
      (CoreJson.objects(json, 'items') as List<dynamic>?)
          ?.map(
            (e) => FollowedAnswer.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList() ??
      [],
);
