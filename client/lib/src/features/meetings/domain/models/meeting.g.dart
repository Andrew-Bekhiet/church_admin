// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'meeting.dart';

// **************************************************************************
// QueryableFieldsGenerator
// **************************************************************************

class MeetingFields {
  factory MeetingFields() => _instance;

  MeetingFields._();

  static final MeetingFields _instance = MeetingFields._();

  final FieldMetadata<Meeting> id = FieldMetadata<Meeting>(
    getValue: (obj) => obj is Meeting ? obj.id : null,
    parentType: Meeting,
    name: 'id',
    label: '=',
    isCodeOnly: false,
    operators: {...MultiSelectOperator.values},
  );

  final FieldMetadata<String> name = FieldMetadata<String>(
    getValue: (obj) => obj is Meeting ? obj.name : null,
    parentType: Meeting,
    name: 'name',
    label: t.meetings.meetingFields.name,
    isCodeOnly: false,
    operators: {...StringOperator.values},
  );

  final FieldMetadata<MeetingAudience> audience =
      FieldMetadata<MeetingAudience>(
        getValue: (obj) => obj is Meeting ? obj.audience : null,
        parentType: Meeting,
        name: 'audience',
        label: 'audience',
        isCodeOnly: false,
        operators: {...MultiSelectOperator.values},
      );

  final FieldMetadata<bool> isArchived = FieldMetadata<bool>(
    getValue: (obj) => obj is Meeting ? obj.isArchived : null,
    parentType: Meeting,
    name: 'isArchived',
    label: 'isArchived',
    isCodeOnly: false,
    operators: {...BooleanOperator.values},
  );

  final FieldMetadata<bool> showKodasCheckbox = FieldMetadata<bool>(
    getValue: (obj) => obj is Meeting ? obj.showKodasCheckbox : null,
    parentType: Meeting,
    name: 'showKodasCheckbox',
    label: 'showKodasCheckbox',
    isCodeOnly: false,
    operators: {...BooleanOperator.values},
  );

  final FieldMetadata<Color> color = FieldMetadata<Color>(
    getValue: (obj) => obj is Meeting ? obj.color : null,
    parentType: Meeting,
    name: 'color',
    label: t.meetings.meetingFields.color,
    isCodeOnly: false,
    operators: {
      ...ColorOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<Service> service = FieldMetadata<Service>(
    getValue: (obj) => obj is Meeting ? obj.service : null,
    parentType: Meeting,
    name: 'service',
    label: t.meetings.meetingFields.service,
    isCodeOnly: false,
    operators: {
      ...MultiSelectOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<int> serviceStudyYear = FieldMetadata<int>(
    getValue: (obj) => obj is Meeting ? obj.serviceStudyYear : null,
    parentType: Meeting,
    name: 'serviceStudyYear',
    label: 'serviceStudyYear',
    isCodeOnly: false,
    operators: {
      ...PrimitiveOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<StudyYear> studyYear = FieldMetadata<StudyYear>(
    getValue: (obj) => obj is Meeting ? obj.studyYear : null,
    parentType: Meeting,
    name: 'studyYear',
    label: t.meetings.meetingFields.studyYear,
    isCodeOnly: false,
    operators: {
      ...MultiSelectOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  final FieldMetadata<Gender> serviceGender = FieldMetadata<Gender>(
    getValue: (obj) => obj is Meeting ? obj.serviceGender : null,
    parentType: Meeting,
    name: 'serviceGender',
    label: t.meetings.meetingFields.serviceGender,
    isCodeOnly: false,
    operators: {...GenderOperator.values},
  );

  final FieldMetadata<Group> group = FieldMetadata<Group>(
    getValue: (obj) => obj is Meeting ? obj.group : null,
    parentType: Meeting,
    name: 'group',
    label: t.meetings.meetingFields.group,
    isCodeOnly: false,
    operators: {
      ...MultiSelectOperator.values,
      PrimitiveOperator.isNull,
      PrimitiveOperator.isNotNull,
    },
  );

  late final List<FieldMetadata<Object>> allFields = [
    id,
    name,
    audience,
    isArchived,
    showKodasCheckbox,
    color,
    service,
    serviceStudyYear,
    studyYear,
    serviceGender,
    group,
  ];

  late final Map<String, FieldMetadata<Object>> allFieldsByName = {
    'id': id,
    'name': name,
    'audience': audience,
    'isArchived': isArchived,
    'showKodasCheckbox': showKodasCheckbox,
    'color': color,
    'service': service,
    'serviceStudyYear': serviceStudyYear,
    'studyYear': studyYear,
    'serviceGender': serviceGender,
    'group': group,
  };
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Meeting _$MeetingFromJson(Map json) => Meeting(
  id: json['id'] as String? ?? '',
  name: json['name'] as String? ?? '',
  audience:
      $enumDecodeNullable(_$MeetingAudienceEnumMap, json['audience']) ??
      MeetingAudience.personsAndServants,
  isArchived: json['isArchived'] as bool? ?? false,
  showKodasCheckbox: json['showKodasCheckbox'] as bool? ?? true,
  serviceGender: json['serviceGender'] == null
      ? Gender.any
      : const GenderIsMaleConverter().fromJson(json['serviceGender'] as bool?),
  autoAttendanceRecordsServants:
      json['autoAttendanceRecordsServants'] as bool? ?? false,
  color: colorFromInt((json['color'] as num?)?.toInt()),
  serviceId: json['serviceId'] as String?,
  service: json['service'] == null
      ? null
      : Service.fromJson(Map<String, Object?>.from(json['service'] as Map)),
  serviceStudyYear: (json['serviceStudyYear'] as num?)?.toInt(),
  studyYear: json['studyYear'] == null
      ? null
      : StudyYear.fromJson(Map<String, Object?>.from(json['studyYear'] as Map)),
  groupId: json['groupId'] as String?,
  group: json['group'] == null
      ? null
      : Group.fromJson(Map<String, Object?>.from(json['group'] as Map)),
  autoAttendanceWeekday: (json['autoAttendanceWeekday'] as num?)?.toInt(),
  autoAttendanceStartTime: _$JsonConverterFromJson<String, TimeOfDay>(
    json['autoAttendanceStartTime'],
    const TimeOfDayConverter().fromJson,
  ),
  autoAttendanceEndTime: _$JsonConverterFromJson<String, TimeOfDay>(
    json['autoAttendanceEndTime'],
    const TimeOfDayConverter().fromJson,
  ),
  autoCommunionStartTime: _$JsonConverterFromJson<String, TimeOfDay>(
    json['autoCommunionStartTime'],
    const TimeOfDayConverter().fromJson,
  ),
  autoCommunionEndTime: _$JsonConverterFromJson<String, TimeOfDay>(
    json['autoCommunionEndTime'],
    const TimeOfDayConverter().fromJson,
  ),
);

Map<String, dynamic> _$MeetingToJson(Meeting instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'audience': _$MeetingAudienceEnumMap[instance.audience]!,
  'isArchived': instance.isArchived,
  'showKodasCheckbox': instance.showKodasCheckbox,
  'color': colorToInt(instance.color),
  'serviceId': instance.serviceId,
  'service': instance.service?.toJson(),
  'serviceStudyYear': instance.serviceStudyYear,
  'studyYear': instance.studyYear?.toJson(),
  'serviceGender': const GenderIsMaleConverter().toJson(instance.serviceGender),
  'groupId': instance.groupId,
  'group': instance.group?.toJson(),
  'autoAttendanceWeekday': instance.autoAttendanceWeekday,
  'autoAttendanceStartTime': _$JsonConverterToJson<String, TimeOfDay>(
    instance.autoAttendanceStartTime,
    const TimeOfDayConverter().toJson,
  ),
  'autoAttendanceEndTime': _$JsonConverterToJson<String, TimeOfDay>(
    instance.autoAttendanceEndTime,
    const TimeOfDayConverter().toJson,
  ),
  'autoCommunionStartTime': _$JsonConverterToJson<String, TimeOfDay>(
    instance.autoCommunionStartTime,
    const TimeOfDayConverter().toJson,
  ),
  'autoCommunionEndTime': _$JsonConverterToJson<String, TimeOfDay>(
    instance.autoCommunionEndTime,
    const TimeOfDayConverter().toJson,
  ),
  'autoAttendanceRecordsServants': instance.autoAttendanceRecordsServants,
};

const _$MeetingAudienceEnumMap = {
  MeetingAudience.onlyPersons: 'onlyPersons',
  MeetingAudience.onlyServants: 'onlyServants',
  MeetingAudience.personsAndServants: 'personsAndServants',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
