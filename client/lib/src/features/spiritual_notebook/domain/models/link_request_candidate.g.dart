// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'link_request_candidate.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LinkRequestCandidate _$LinkRequestCandidateFromJson(Map json) =>
    LinkRequestCandidate(
      name: json['name'] as String? ?? '',
      personRef: json['person_ref'] as String?,
      birthDate: json['birth_date'] as String?,
      phoneMatches: $enumDecodeNullable(
        _$PhoneMatchEnumMap,
        json['phone_matches'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
    );

const _$PhoneMatchEnumMap = {
  PhoneMatch.self: 'self',
  PhoneMatch.father: 'father',
  PhoneMatch.mother: 'mother',
};
