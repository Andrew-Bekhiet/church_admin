import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/advanced_query.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/logical_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/phone_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:collection/collection.dart';
import 'package:rxdart/rxdart.dart';

class AdvancedSearchController {
  static const Duration typingSettleDuration = Duration(milliseconds: 500);

  final AnalyticsService _analyticsService;
  final QueryableFields queryableFields;

  late final StreamSubscription<void> _configSubscription;

  Timer? _typedEditSettling;

  final BehaviorSubject<AdvancedQuery> _query = BehaviorSubject.seeded(
    AdvancedQuery(
      queryableType: AdvancedQueriesMetadata().person,
      filters: [
        Filter(PersonFields().name, StringOperator.contains, ''),
      ],
      orderBy: [
        OrderBy(field: PersonFields().name),
      ],
    ),
  );

  Stream<AdvancedQuery> get queryStream => _query.stream;

  Stream<QueryableType> get selectedTypeStream =>
      _query.map((q) => q.queryableType).distinct();

  Stream<LogicalOperator> get logicalOperatorStream =>
      _query.map((q) => q.logicalOperator).distinct();

  Stream<List<Filter>> get filtersStream => _query
      .map((q) => q.filters)
      .distinct(const ListEquality<Filter>().equals);

  Stream<int?> get limitStream => _query.map((q) => q.limit).distinct();

  Stream<List<OrderBy>> get orderByStream => _query
      .map((q) => q.orderBy)
      .distinct(const ListEquality<OrderBy>().equals);

  AdvancedQuery get query => _query.value;

  QueryableType get selectedQueryableType => _query.value.queryableType;

  LogicalOperator get logicalOperator => _query.value.logicalOperator;

  List<Filter> get filters => _query.value.filters;

  int? get limit => _query.value.limit;

  List<OrderBy> get orderBy => _query.value.orderBy;

  AdvancedSearchController({
    required this._analyticsService,
    required this.queryableFields,
    required Stream<void> configChanges,
  }) {
    _configSubscription = configChanges.listen(
      (_) => changeQuery(query),
    );
  }

  void trackOpen({
    required bool hasInitialQuery,
    required bool isAutoExecuted,
  }) => _analyticsService.track(
    AdvancedSearchOpen(
      hasInitialQuery: hasInitialQuery,
      isAutoExecuted: isAutoExecuted,
    ),
  );

  void trackQuerySubmit({required bool isAutoExecuted}) =>
      _analyticsService.track(
        AdvancedSearchQuerySubmit(query, isAutoExecuted: isAutoExecuted),
      );

  void trackQueryShare() =>
      _analyticsService.track(const AdvancedSearchQueryShare());

  StreamSubscription<String> trackResultsSearchesIn(Stream<String?> searches) =>
      searches
          .debounceTime(typingSettleDuration)
          .whereType<String>()
          .where((search) => search.isNotEmpty)
          .listen(
            (search) => _analyticsService.track(
              AdvancedSearchResultsSearchRun(queryLength: search.length),
            ),
          );

  void changeQuery(AdvancedQuery value) =>
      _query.add(queryableFields.allowedPartOfQuery(value));

  void changeSelectedQueryableType(QueryableType queryableType) {
    final defaultField = queryableFields
        .filterableOf(queryableType)
        .firstWhere(
          (f) => f != queryableType.keyField && f.operators.isNotEmpty,
          orElse: () => queryableFields.filterableOf(queryableType).first,
        );

    final defaultOrderField = defaultField.isOrderable
        ? defaultField
        : queryableFields.orderableOf(queryableType).firstOrNull;

    _maybeTrackQueryableTypeChange(queryableType);
    changeQuery(
      AdvancedQuery(
        name: query.name,
        queryableType: queryableType,
        filters: [
          Filter(
            defaultField,
            defaultField.operators.first,
            '',
          ),
        ],
        orderBy: [
          if (defaultOrderField case final field?) OrderBy(field: field),
        ],
      ),
    );
  }

  void changeFilters(List<Filter> newFilters) {
    for (final filter in newFilters) {
      _checkFilterType(filter);
    }

    _maybeTrackFilterEdit(filters, newFilters);
    changeQuery(query.copyWith(filters: newFilters));
  }

  void addFilter(Filter newFilter) {
    _checkFilterType(newFilter);

    changeFilters([...filters, newFilter]);
  }

  void replaceFilter(int index, Filter newFilter) {
    _checkFilterType(newFilter);

    changeFilters(
      filters
          .mapIndexed(
            (i, e) => i == index ? newFilter : e,
          )
          .toList(),
    );
  }

  void _checkFilterType(Filter filter) {
    if (filter.field.parentQueryableType != selectedQueryableType) {
      throw ArgumentError(
        'Expected all filters to be of type ${selectedQueryableType.type}, '
        'but got ${filter.field.parentQueryableType.type}',
      );
    }
  }

  void removeFilterAt(int index) {
    changeFilters(filters.whereIndexed((i, _) => i != index).toList());
  }

  void changeLimit(int? limit) {
    _maybeTrackLimitChange(this.limit, limit);
    changeQuery(query.copyWith(limit: limit));
  }

  void clearLimit() {
    _dropTypedEdit();
    _trackQueryEdit();
    changeQuery(query.copyWith(limit: null));
  }

  void changeOrderBy(List<OrderBy> orderBy) =>
      changeQuery(query.copyWith(orderBy: orderBy));

  void addOrderBy(OrderBy newOrderBy) {
    _trackQueryEdit();
    changeOrderBy([...orderBy, newOrderBy]);
  }

  void replaceOrderBy(int index, OrderBy newOrderBy) {
    _maybeTrackOrderByReplacement(index, newOrderBy);
    changeOrderBy(
      orderBy
          .mapIndexed(
            (i, e) => i == index ? newOrderBy : e,
          )
          .toList(),
    );
  }

  void removeOrderByAt(int index) {
    _trackQueryEdit();
    changeOrderBy(orderBy.whereIndexed((i, _) => i != index).toList());
  }

  void _trackQueryEdit() {
    _analyticsService.track(const AdvancedSearchQueryEdit());
  }

  void _trackQueryEditOnceTypingSettles() {
    _typedEditSettling?.cancel();
    _typedEditSettling = Timer(typingSettleDuration, _trackQueryEdit);
  }

  void _dropTypedEdit() => _typedEditSettling?.cancel();

  void _maybeTrackQueryableTypeChange(QueryableType next) {
    if (next == selectedQueryableType) return;

    _trackQueryEdit();
  }

  void _maybeTrackOrderByReplacement(int index, OrderBy replacement) {
    if (orderBy.elementAtOrNull(index) == replacement) return;

    _trackQueryEdit();
  }

  void _maybeTrackFilterEdit(List<Filter> previous, List<Filter> next) {
    if (const ListEquality<Filter>().equals(previous, next)) return;

    if (_isTypedValueEdit(previous, next)) {
      _trackQueryEditOnceTypingSettles();

      return;
    }

    _trackQueryEdit();
  }

  bool _isTypedValueEdit(List<Filter> previous, List<Filter> next) {
    if (previous.length != next.length) return false;

    final changedFilters = [
      for (final (i, filter) in previous.indexed)
        if (filter != next[i]) (filter, next[i]),
    ];

    return switch (changedFilters) {
      [(final before, final after)] =>
        before.field == after.field &&
            before.operator == after.operator &&
            (after.operator is StringOperator ||
                after.operator is PhoneOperator),
      _ => false,
    };
  }

  void _maybeTrackLimitChange(int? previous, int? next) {
    switch ((previous, next)) {
      case (null, _?):
        _trackQueryEdit();
      case (final previous?, final typed?) when typed != previous:
        _trackQueryEditOnceTypingSettles();
      case (_?, null):
        _dropTypedEdit();
      default:
    }
  }

  Future<void> dispose() async {
    _dropTypedEdit();
    await _configSubscription.cancel();
    await _query.close();
  }
}
