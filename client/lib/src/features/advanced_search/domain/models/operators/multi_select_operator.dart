import 'package:church_admin/src/core/services/router/serializable_extra.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operator.dart';
import 'package:church_admin/src/features/data_entry/domain/models/id.dart';
import 'package:church_admin/src/features/data_entry/domain/models/labeled_enum.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_enum_with_id.dart';

/// An Operator that allows filtering by multiple values of a specific type.
///
/// Example:
/// Person.area -> MultiSelectOperator.anyOf -> [Area(id: '1'), Area(id: '2')]
/// Person.color -> MultiSelectOperator.noneOf -> [Color.red, Color.blue]
/// User.permissions -> MultiSelectOperator.anyOf -> [UserPermission.readAllData, UserPermission.writeAllData]
enum MultiSelectOperator<V extends Object> implements Operator<List<V>?> {
  anyOf._('_in', 'أي من'),
  noneOf._('_nin', 'ليس أي من'),
  isEmpty._('isEmpty', 'فارغ'),
  isNotEmpty._('isNotEmpty', 'ليس فارغاً');

  @override
  final String label;

  final String name;

  @override
  String get serializationId => 'MultiSelectOperator.$name';

  @override
  bool get acceptsValue => !{isEmpty, isNotEmpty}.contains(this);

  const MultiSelectOperator._(this.name, this.label);

  @override
  Json queryToJson(FieldMetadata field, List<V>? filterValue) {
    if (filterValue == null || this == MultiSelectOperator.isNotEmpty) {
      return field.queryToJson({});
    } else if (this == MultiSelectOperator.isEmpty) {
      return {'_not': field.queryToJson({})};
    }

    final keyField = field.fieldQueryableType?.keyField;
    final value = switch (filterValue) {
      final List<ViewableEnumWithID> filterValue => {
        name: filterValue.map((e) => e.id).toList(),
      },
      final List<String> filterValue => {
        name: filterValue,
      },
      final List<Object> filterValue
          when keyField != null && field.referencedObjectType == null =>
        {name: filterValue.map(keyField.getValue).toList()},
      final List<Object> filterValue when keyField != null => {
        keyField.name: {
          name: filterValue.map(keyField.getValue).toList(),
        },
      },
      final List<ID> filterValue => {
        'id': {
          name: filterValue.map((e) => e.id).toList(),
        },
      },
      _ => throw UnsupportedError(
        'MultiSelectOperator does not support $name: $filterValue',
      ),
    };

    return field.queryToJson(value);
  }

  @override
  Object? serializeValue(List<V>? value) {
    return switch (this) {
      MultiSelectOperator.isNotEmpty => null,
      _ => switch (value) {
        final List<ViewableEnumWithID> value => {
          'type':
              (AdvancedQueriesMetadata().allQueryablesByType[value
                          .first
                          .enumValue
                          .runtimeType] ??
                      (throw StateError(
                        '${value.first.enumValue.runtimeType} is not a registered queryable type',
                      )))
                  .name,
          'value': value.map((e) => e.id).toList(),
        },
        final List<SerializableExtra> value => {
          'type': value.first.typeName,
          'value': value.map((e) => e.toJson()).toList(),
        },
        _ => throw UnsupportedError(
          'MultiSelectOperator does not support $name: $value',
        ),
      },
    };
  }

  @override
  List<V>? deserializeValue(Object? data) {
    if (data == null) {
      return null;
    }

    if (data case {'type': final type, 'value': final List<String> value}) {
      final byName =
          AdvancedQueriesMetadata().allQueryables
              .where((q) => q.name == type)
              .map((q) => q.byName)
              .nonNulls
              .firstOrNull ??
          (throw Exception('Cannot deserialize $data to List<$V>'));

      return value
          .map((e) => ViewableEnumWithID.wrap(byName(e) as LabeledEnum) as V)
          .toList();
    } else if (data case {
      'type': final type,
      'value': final List<Json> value,
    }) {
      final fromJson =
          AdvancedQueriesMetadata().allQueryables
              .where((q) => q.name == type)
              .map((q) => q.fromJson)
              .nonNulls
              .firstOrNull ??
          (throw Exception('Cannot deserialize $data to List<$V>'));

      return value.map((e) => fromJson(e) as V).toList();
    }

    throw UnsupportedError(
      'MultiSelectOperator does not support $name: $data',
    );
  }
}
