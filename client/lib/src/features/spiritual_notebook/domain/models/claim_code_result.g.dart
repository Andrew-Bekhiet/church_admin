// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'claim_code_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClaimCodeResult _$ClaimCodeResultFromJson(Map json) => ClaimCodeResult(
  code: json['code'] as String? ?? '',
  expiresAt: CoreJson.time(json['expires_at']),
);
