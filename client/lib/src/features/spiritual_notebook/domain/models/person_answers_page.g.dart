// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'person_answers_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PersonAnswersPage _$PersonAnswersPageFromJson(Map json) => PersonAnswersPage(
  items:
      (CoreJson.objects(json, 'items') as List<dynamic>?)
          ?.map(
            (e) => FollowedAnswer.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList() ??
      [],
  nextCursor: json['next_cursor'] as String?,
);
