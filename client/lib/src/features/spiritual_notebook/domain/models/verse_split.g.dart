// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'verse_split.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerseSplit _$VerseSplitFromJson(Map json) => VerseSplit(
  verseCount: (json['verse_count'] as num?)?.toInt() ?? 0,
  lastDay: json['last_day'] as String? ?? '',
  days:
      (CoreJson.objects(json, 'days') as List<dynamic>?)
          ?.map((e) => SplitDay.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList() ??
      [],
);
