// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'encouragement_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EncouragementResult _$EncouragementResultFromJson(Map json) =>
    EncouragementResult(
      sent:
          (CoreJson.list(json, 'sent') as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      skippedReasons:
          (EncouragementResult._skippedReasons(json, 'skipped') as Map?)?.map(
            (k, e) => MapEntry(k as String, e as String),
          ) ??
          {},
    );
