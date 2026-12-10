// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'medal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EarnedMedal _$EarnedMedalFromJson(Map json) => EarnedMedal(
  awardedOn: CairoDay.tryParseWire(json['awarded_on'] as String?),
  key: json['key'] as String? ?? '',
  category:
      $enumDecodeNullable(
        _$MedalCategoryEnumMap,
        json['category'],
        unknownValue: MedalCategory.other,
      ) ??
      MedalCategory.other,
  grade: $enumDecodeNullable(
    _$MedalGradeEnumMap,
    json['grade'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
);

const _$MedalCategoryEnumMap = {
  MedalCategory.streak: 'streak',
  MedalCategory.completeDays: 'complete_days',
  MedalCategory.tree: 'tree',
  MedalCategory.fruits: 'fruits',
  MedalCategory.level: 'level',
  MedalCategory.other: '',
};

const _$MedalGradeEnumMap = {
  MedalGrade.bronze: 'bronze',
  MedalGrade.silver: 'silver',
  MedalGrade.gold: 'gold',
  MedalGrade.diamond: 'diamond',
};

LockedMedal _$LockedMedalFromJson(Map json) => LockedMedal(
  key: json['key'] as String? ?? '',
  category:
      $enumDecodeNullable(
        _$MedalCategoryEnumMap,
        json['category'],
        unknownValue: MedalCategory.other,
      ) ??
      MedalCategory.other,
  grade: $enumDecodeNullable(
    _$MedalGradeEnumMap,
    json['grade'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  condition: MedalCondition.tryFromJson(json['condition']),
  progress: CoreJson.objectOrNull(json, 'progress') == null
      ? null
      : MedalProgress.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'progress') as Map,
          ),
        ),
);
