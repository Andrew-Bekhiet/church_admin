// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'own_items.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OwnItems _$OwnItemsFromJson(Map json) => OwnItems(
  isAvailable: json['available'] as bool? ?? false,
  weekdays:
      (CoreJson.objects(json, 'weekdays') as List<dynamic>?)
          ?.map(
            (e) => RuleWeekday.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList() ??
      [],
  offeredItems:
      (CoreJson.objects(json, 'offered_items') as List<dynamic>?)
          ?.map((e) => RuleItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList() ??
      [],
  effectiveDate: json['effective_date'] as String?,
);
