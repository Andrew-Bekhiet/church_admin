// GENERATED CODE - DO NOT MODIFY BY HAND

// coverage:ignore-file
// ignore_for_file: type=lint

part of 'discipline.dart';

// **************************************************************************
// QueryableFieldsGenerator
// **************************************************************************

class DisciplineFields {
  factory DisciplineFields() => _instance;

  DisciplineFields._();

  static final DisciplineFields _instance = DisciplineFields._();

  final FieldMetadata<Discipline> id = FieldMetadata<Discipline>(
    getValue: (obj) => obj is Discipline ? obj.id : null,
    parentType: Discipline,
    name: 'id',
    label: '=',
    isCodeOnly: false,
    operators: {...MultiSelectOperator.values},
  );

  final FieldMetadata<String> name = FieldMetadata<String>(
    getValue: (obj) => obj is Discipline ? obj.name : null,
    parentType: Discipline,
    name: 'name',
    label: t.people.disciplineFields.name,
    isCodeOnly: false,
    operators: {...StringOperator.values},
  );

  final FieldMetadata<Qualification> qualification =
      FieldMetadata<Qualification>(
        getValue: (obj) => obj is Discipline ? obj.qualification : null,
        parentType: Discipline,
        name: 'qualification',
        label: t.people.disciplineFields.qualification,
        isCodeOnly: false,
        operators: {
          ...MultiSelectOperator.values,
          PrimitiveOperator.isNull,
          PrimitiveOperator.isNotNull,
        },
      );

  final FieldMetadata<College> college = FieldMetadata<College>(
    getValue: (obj) => obj is Discipline ? obj.college : null,
    parentType: Discipline,
    name: 'college',
    label: t.people.disciplineFields.college,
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
    qualification,
    college,
  ];

  late final Map<String, FieldMetadata<Object>> allFieldsByName = {
    'id': id,
    'name': name,
    'qualification': qualification,
    'college': college,
  };
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Discipline _$DisciplineFromJson(Map json) => Discipline(
  id: json['id'] as String? ?? '',
  name: json['name'] as String? ?? '',
  qualification: json['qualification'] == null
      ? null
      : Qualification.fromJson(
          Map<String, Object?>.from(json['qualification'] as Map),
        ),
  college: json['college'] == null
      ? null
      : College.fromJson(Map<String, Object?>.from(json['college'] as Map)),
);

Map<String, dynamic> _$DisciplineToJson(Discipline instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'qualification': instance.qualification?.toJson(),
      'college': instance.college?.toJson(),
    };
