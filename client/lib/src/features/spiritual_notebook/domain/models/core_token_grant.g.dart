// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'core_token_grant.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CoreTokenGrant _$CoreTokenGrantFromJson(Map json) => CoreTokenGrant(
  accessToken: json['access_token'] as String? ?? '',
  refreshToken: json['refresh_token'] as String? ?? '',
  expiresIn: (json['expires_in'] as num?)?.toInt() ?? 900,
  accountId: json['account_id'] as String? ?? '',
);
