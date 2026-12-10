// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'edit_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EditRequest _$EditRequestFromJson(Map json) => EditRequest(
  id: json['id'] as String? ?? '',
  personRef: json['person_ref'] as String? ?? '',
  displayName: json['display_name'] as String? ?? '',
  state: json['state'] as String? ?? 'pending',
  changes: (EditRequest._knownFields(json, 'changes') as Map).map(
    (k, e) => MapEntry($enumDecode(_$EditRequestFieldEnumMap, k), e),
  ),
  current: (EditRequest._knownFields(json, 'current') as Map).map(
    (k, e) => MapEntry($enumDecode(_$EditRequestFieldEnumMap, k), e),
  ),
  note: json['note'] as String?,
  appliedIn: json['applied_in'] as String?,
  reason: json['reason'] as String?,
  createdAt: CoreJson.time(json['created_at']),
);

const _$EditRequestFieldEnumMap = {
  EditRequestField.name: 'name',
  EditRequestField.birthDate: 'birth_date',
  EditRequestField.gender: 'gender',
  EditRequestField.studyYear: 'study_year',
  EditRequestField.phone: 'phone',
  EditRequestField.fatherPhone: 'father_phone',
  EditRequestField.motherPhone: 'mother_phone',
};
