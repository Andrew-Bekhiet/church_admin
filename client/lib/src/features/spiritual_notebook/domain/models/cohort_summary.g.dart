// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'cohort_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CohortSummary _$CohortSummaryFromJson(Map json) => CohortSummary(
  cohortId: json['cohort_id'] as String? ?? '',
  day: json['day'] as String? ?? '',
  items:
      (CoreJson.objects(json, 'items') as List<dynamic>?)
          ?.map(
            (e) => CohortMemberSummary.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList() ??
      [],
);
