import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/data_entry/application/viewable_object_service.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

class QueryableType<T extends Object> with Equatable {
  final String name;
  final String label;
  final Map<String, FieldMetadata> fieldsMetadataByName;
  final List<FieldMetadata> fieldsMetadata;
  final List<T> enumValues;
  final bool isEnum;
  final T Function(Json)? fromJson;
  final T Function(String)? byName;
  final FieldMetadata? keyField;

  Type get type => T;

  Iterable<FieldMetadata> get filterableFields => fieldsMetadata.where(
    (field) => !field.isCodeOnly && field.isEnabled,
  );

  Iterable<FieldMetadata> get orderableFields => filterableFields.where(
    (field) => field.isOrderable,
  );

  StreamableDAO? get dao =>
      isEnum ? null : DatabaseService.I.daosByType[T] as StreamableDAO?;

  bool get isSelectableAsReference => isEnum || dao != null;

  IconData get icon => ViewableObjectService.I.getDefaultIconFor<T>();

  @override
  List<Object?> get props => [
    name,
    label,
    fieldsMetadataByName,
    fromJson,
    keyField,
  ];

  QueryableType({
    required this.name,
    required this.label,
    required T Function(Json) this.fromJson,
    this.fieldsMetadataByName = const {},
    this.fieldsMetadata = const [],
    this.keyField,
  }) : byName = null,
       enumValues = const [],
       isEnum = false;

  QueryableType.enum$({
    required this.name,
    required this.label,
    required T Function(String) this.byName,
    required this.enumValues,
  }) : fieldsMetadataByName = const {},
       fieldsMetadata = const [],
       fromJson = null,
       isEnum = true,
       keyField = null;

  bool hasField(String fieldName) {
    return fieldsMetadataByName.containsKey(fieldName);
  }
}
