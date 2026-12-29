// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'cohort_question.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CohortQuestion _$CohortQuestionFromJson(Map json) => CohortQuestion(
  key: json['key'] as String? ?? '',
  question: RuleQuestion.fromJson(
    Map<String, dynamic>.from(CoreJson.object(json, 'question') as Map),
  ),
  weekdays: CohortQuestion._weekdaysFromJson(json['weekdays'] as List?),
  ruleId: json['rule_id'] as String? ?? '',
  cohortName: json['cohort_name'] as String? ?? '',
);
