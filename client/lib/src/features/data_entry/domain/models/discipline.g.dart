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
    label: 'الاسم',
    isCodeOnly: false,
    operators: {...StringOperator.values},
  );

  late final List<FieldMetadata<Object>> allFields = [id, name];

  late final Map<String, FieldMetadata<Object>> allFieldsByName = {
    'id': id,
    'name': name,
  };
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Discipline _$DisciplineFromJson(Map json) => Discipline(
  id: json['id'] as String? ?? '',
  name: json['name'] as String? ?? '',
);

Map<String, dynamic> _$DisciplineToJson(Discipline instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};
