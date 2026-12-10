// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'link_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LinkRequest _$LinkRequestFromJson(Map json) => LinkRequest(
  id: json['id'] as String? ?? '',
  state:
      $enumDecodeNullable(
        _$LinkRequestStateEnumMap,
        json['state'],
        unknownValue: LinkRequestState.pending,
      ) ??
      LinkRequestState.pending,
  tier:
      $enumDecodeNullable(
        _$LinkRequestTierEnumMap,
        json['tier'],
        unknownValue: LinkRequestTier.weak,
      ) ??
      LinkRequestTier.weak,
  twin: json['twin'] as bool? ?? false,
  source:
      $enumDecodeNullable(
        _$LinkRequestSourceEnumMap,
        json['source'],
        unknownValue: LinkRequestSource.join,
      ) ??
      LinkRequestSource.join,
  typedName: LinkRequest._inTyped(json, 'name') as String? ?? '',
  held:
      (CoreJson.objects(json, 'held') as List<dynamic>?)
          ?.map(
            (e) => LinkRequestCandidate.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList() ??
      [],
  typedBirthDate: LinkRequest._inTyped(json, 'birth_date') as String?,
  written: CoreJson.objectOrNull(json, 'written') == null
      ? null
      : LinkRequestWritten.fromJson(
          Map<String, dynamic>.from(
            CoreJson.objectOrNull(json, 'written') as Map,
          ),
        ),
  createdAt: CoreJson.time(json['created_at']),
);

const _$LinkRequestStateEnumMap = {
  LinkRequestState.provisional: 'provisional',
  LinkRequestState.pending: 'pending',
  LinkRequestState.approved: 'approved',
  LinkRequestState.rejected: 'rejected',
};

const _$LinkRequestTierEnumMap = {
  LinkRequestTier.high: 'high',
  LinkRequestTier.medium: 'medium',
  LinkRequestTier.weak: 'weak',
};

const _$LinkRequestSourceEnumMap = {
  LinkRequestSource.join: 'join',
  LinkRequestSource.sibling: 'sibling',
  LinkRequestSource.written: 'written',
};
