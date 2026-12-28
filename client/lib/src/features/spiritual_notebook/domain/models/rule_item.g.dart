// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'rule_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RuleItem _$RuleItemFromJson(Map json) => RuleItem(
  key: json['key'] as String? ?? '',
  type:
      $enumDecodeNullable(
        _$CoreItemTypeEnumMap,
        json['type'],
        unknownValue: CoreItemType.count,
      ) ??
      CoreItemType.check,
  target: (json['target'] as num?)?.toInt() ?? 1,
  core: json['core'] as bool? ?? false,
  title: json['title'] as String?,
  reading: CoreJson.objectOrNull(json, 'reading') == null
      ? null
      : ReadingSpec.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'reading') as Map,
          ),
        ),
  source: CoreJson.objectOrNull(json, 'source') == null
      ? null
      : ItemSource.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'source') as Map,
          ),
        ),
  ownTarget: (json['own_target'] as num?)?.toInt(),
  raisedBy: CoreJson.objectOrNull(json, 'raised_by') == null
      ? null
      : ItemSource.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'raised_by') as Map,
          ),
        ),
  question: CoreJson.objectOrNull(json, 'question') == null
      ? null
      : RuleQuestion.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'question') as Map,
          ),
        ),
  verses: CoreJson.objectOrNull(json, 'verses') == null
      ? null
      : RuleVerses.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'verses') as Map,
          ),
        ),
);

Map<String, dynamic> _$RuleItemToJson(RuleItem instance) => <String, dynamic>{
  'key': instance.key,
  'target': instance.target,
};

const _$CoreItemTypeEnumMap = {
  CoreItemType.check: 'check',
  CoreItemType.count: 'count',
};
