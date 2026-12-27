import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/advanced_query.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/list_arrangement.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/logical_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/redirecting_field_metadata.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';
import 'package:riverpod/riverpod.dart';

/// The fields that a query may use at this moment: feature flags switch some of
/// them off, and a field that refers to a type without a list cannot be chosen.
class QueryableFields {
  static final provider = Provider<QueryableFields>(
    (ref) => QueryableFields(
      dataChecksEnabled: () =>
          ref.read(featureFlagsRepoProvider).enableDataChecks,
      hasListOf: (type) =>
          ref.read(databaseServiceProvider).daosByType.containsKey(type),
    ),
  );

  static bool _always([Type? _]) => true;

  final bool Function() _dataChecksEnabled;
  final bool Function(Type type) _hasListOf;

  bool get areDataChecksEnabled => _dataChecksEnabled();

  const QueryableFields({
    required this._dataChecksEnabled,
    required this._hasListOf,
  });

  const QueryableFields.all()
    : _dataChecksEnabled = _always,
      _hasListOf = _always;

  bool allows(FieldMetadata field) => switch (field) {
    RedirectingFieldMetadata(:final parentField, :final targetField) =>
      allows(parentField) && allows(targetField),
    _ =>
      (field.type != DataCheck && field.parentType != DataCheck) ||
          areDataChecksEnabled,
  };

  Iterable<FieldMetadata> filterableOf(QueryableType type) =>
      type.fieldsMetadata.where((field) => !field.isCodeOnly && allows(field));

  Iterable<FieldMetadata> orderableOf(QueryableType type) =>
      filterableOf(type).where((field) => field.isOrderable);

  bool canSearch(QueryableType type) => !type.isEnum && _hasListOf(type.type);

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

  AdvancedQuery allowedPartOfQuery(AdvancedQuery query) => query.copyWith(
    filters: allowedFilters(query.filters),
    orderBy: allowedOrderBys(query.orderBy),
  );

  ListArrangement allowedPartOfArrangement(ListArrangement arrangement) =>
      ListArrangement(
        orderBy: allowedOrderBys(arrangement.orderBy),
        secondLineField: allowedOrNull(arrangement.secondLineField),
      );

  FieldMetadata? allowedOrNull(FieldMetadata? field) =>
      field != null && allows(field) ? field : null;

  List<Filter>? allowedFiltersOrNull(Iterable<Filter>? filters) =>
      filters == null ? null : allowedFilters(filters);

  List<OrderBy>? allowedOrderBysOrNull(Iterable<OrderBy>? orderBys) =>
      orderBys == null ? null : allowedOrderBys(orderBys);

  List<OrderBy> allowedOrderBys(Iterable<OrderBy> orderBys) =>
      orderBys.where((orderBy) => allows(orderBy.field)).toList();

  List<Filter> allowedFilters(Iterable<Filter> filters) => [
    for (final filter in filters)
      if (allows(filter.field)) ?_withAllowedChildrenOrNull(filter),
  ];

  Filter? _withAllowedChildrenOrNull(Filter filter) {
    if ((filter.operator, filter.value) case (
      LogicalOperator(),
      final List<Filter> children,
    )) {
      final allowedChildren = allowedFilters(children);

      return allowedChildren.isEmpty
          ? null
          : filter.copyWith(value: allowedChildren);
    }

    return filter;
  }
}
