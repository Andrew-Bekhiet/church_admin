// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'day_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DayView _$DayViewFromJson(Map json) => DayView(
  day: json['day'] as String? ?? '',
  editable: json['editable'] as bool? ?? false,
  items:
      (CoreJson.objects(json, 'items') as List<dynamic>?)
          ?.map((e) => DayItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList() ??
      [],
  complete: json['complete'] as bool? ?? false,
  progress: ProgressSnapshot.fromJson(
    Map<String, dynamic>.from(CoreJson.object(json, 'progress') as Map),
  ),
);
