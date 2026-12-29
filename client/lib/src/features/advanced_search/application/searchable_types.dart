import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:riverpod/riverpod.dart';

/// The types that a search can list. A field that refers to any other type
/// cannot be chosen as a whole, only one of the fields behind it.
class SearchableTypes {
  static final provider = Provider<SearchableTypes>(
    (ref) => SearchableTypes({
      ...ref.watch(databaseServiceProvider).daosByType.keys,
    }),
  );

  final Set<Type> _typesWithList;

  const SearchableTypes(this._typesWithList);

  bool canSearch(QueryableType type) =>
      !type.isEnum && _typesWithList.contains(type.type);

  bool canReference(QueryableType type) => type.isEnum || canSearch(type);

  bool needsSubField(FieldMetadata field) =>
      field.operators.isEmpty ||
      switch (field.fieldQueryableType) {
        final type? => !canReference(type),
        null => false,
      };

  bool canStandAlone(FieldMetadata field) =>
      field.operators.isNotEmpty ||
      switch (field.fieldQueryableType) {
        final type? => canReference(type),
        null => false,
      };
}
