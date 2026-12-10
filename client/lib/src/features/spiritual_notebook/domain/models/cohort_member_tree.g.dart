// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'cohort_member_tree.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CohortMemberTree _$CohortMemberTreeFromJson(Map json) => CohortMemberTree(
  stage: (json['stage'] as num?)?.toInt() ?? 0,
  shape: json['shape'] as String?,
  thirstySince: CoreJson.time(json['thirsty_since']),
);
