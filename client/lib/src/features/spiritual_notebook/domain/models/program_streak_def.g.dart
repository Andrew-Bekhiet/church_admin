// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'program_streak_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProgramStreakDef _$ProgramStreakDefFromJson(Map json) => ProgramStreakDef(
  countedItems:
      (CoreJson.list(json, 'counted_items') as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      [],
  firstMilestones:
      (ProgramStreakDef._sortedMilestones(json, 'first') as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      [],
  milestoneEvery:
      (ProgramStreakDef._inMilestones(json, 'every') as num?)?.toInt() ?? 0,
);
