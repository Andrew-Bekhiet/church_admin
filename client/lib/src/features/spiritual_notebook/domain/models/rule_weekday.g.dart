// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'rule_weekday.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RuleWeekday _$RuleWeekdayFromJson(Map json) => RuleWeekday(
  weekday: (json['weekday'] as num?)?.toInt() ?? 0,
  items:
      (CoreJson.objects(json, 'items') as List<dynamic>?)
          ?.map((e) => RuleItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList() ??
      [],
);

Map<String, dynamic> _$RuleWeekdayToJson(RuleWeekday instance) =>
    <String, dynamic>{
      'weekday': instance.weekday,
      'items': RuleWeekday._itemsToWrite(instance.items),
    };
