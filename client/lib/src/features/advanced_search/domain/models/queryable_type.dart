import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:equatable/equatable.dart';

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

  /// Calls [use] with the type this describes.
  R withType<R>(R Function<E extends Object>() use) => use<T>();

  bool hasField(String fieldName) {
    return fieldsMetadataByName.containsKey(fieldName);
  }
}
