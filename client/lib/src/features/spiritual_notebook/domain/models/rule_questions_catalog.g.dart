// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'rule_questions_catalog.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RuleQuestionsCatalog _$RuleQuestionsCatalogFromJson(Map json) =>
    RuleQuestionsCatalog(
      standing:
          (CoreJson.objects(json, 'items') as List<dynamic>?)
              ?.map(
                (e) => StandingQuestion.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList() ??
          [],
      suggestions:
          (json['suggestions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
