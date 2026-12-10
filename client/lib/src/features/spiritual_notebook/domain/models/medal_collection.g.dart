// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'medal_collection.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MedalCollection _$MedalCollectionFromJson(Map json) => MedalCollection(
  earned:
      (CoreJson.objects(json, 'earned') as List<dynamic>?)
          ?.map(
            (e) => EarnedMedal.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList() ??
      [],
  locked:
      (CoreJson.objects(json, 'locked') as List<dynamic>?)
          ?.map(
            (e) => LockedMedal.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList() ??
      [],
);
