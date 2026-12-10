// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'core_field_error.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CoreFieldError _$CoreFieldErrorFromJson(Map json) => CoreFieldError(
  field: json['field'] as String? ?? '',
  problems:
      (CoreJson.list(json, 'problems') as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      [],
);
