// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'study_year.dart';

// **************************************************************************
// QueryableFieldsGenerator
// **************************************************************************

class _StudyYearFields {
  _StudyYearFields();

  final FieldMetadata<int> order = FieldMetadata<int>(
    getValue: (obj) => obj is StudyYear ? obj.order : null,
    parentType: StudyYear,
    name: 'order',
    label: t.meetings.studyYearFields.order,
    isCodeOnly: false,
    operators: {...PrimitiveOperator.values},
  );

  final FieldMetadata<String> name = FieldMetadata<String>(
    getValue: (obj) => obj is StudyYear ? obj.name : null,
    parentType: StudyYear,
    name: 'name',
    label: t.meetings.studyYearFields.name,
    isCodeOnly: false,
    operators: {...StringOperator.values},
  );

  final FieldMetadata<StudyYear> id = FieldMetadata<StudyYear>(
    getValue: (obj) => obj is StudyYear ? obj.id : null,
    parentType: StudyYear,
    name: 'id',
    label: '=',
    isCodeOnly: false,
    operators: {...MultiSelectOperator.values},
  );

  late final List<FieldMetadata<Object>> allFields = [order, name, id];

  late final Map<String, FieldMetadata<Object>> allFieldsByName = {
    'order': order,
    'name': name,
    'id': id,
  };
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StudyYear _$StudyYearFromJson(Map json) => StudyYear(
  order: (json['order'] as num?)?.toInt() ?? 0,
  name: json['name'] as String? ?? '',
);

Map<String, dynamic> _$StudyYearToJson(StudyYear instance) => <String, dynamic>{
  'order': instance.order,
  'name': instance.name,
};
