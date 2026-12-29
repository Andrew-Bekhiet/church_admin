// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'own_answers_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OwnAnswersPage _$OwnAnswersPageFromJson(Map json) => OwnAnswersPage(
  items:
      (CoreJson.objects(json, 'items') as List<dynamic>?)
          ?.map((e) => OwnAnswer.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList() ??
      [],
  nextCursor: json['next_cursor'] as String?,
);
