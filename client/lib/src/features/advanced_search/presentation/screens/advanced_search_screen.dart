import 'dart:async';
import 'dart:convert';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/widgets/title_search_field.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/advanced_search/application/searchable_types.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/advanced_query.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/logical_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/queryable_type.dart';
import 'package:church_admin/src/features/advanced_search/presentation/controllers/advanced_search_controller.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/advanced_search_limit_field.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/filters_builder.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/order_by_widget.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/selection/selection_aware_app_bar.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/list_selection_host.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

class AdvancedSearchScreen extends ConsumerStatefulWidget {
  final AdvancedQuery? initialQuery;
  final bool autoExecuteInitialQuery;

  const AdvancedSearchScreen({
    this.autoExecuteInitialQuery = false,
    this.initialQuery,
    super.key,
  });

  @override
  ConsumerState<AdvancedSearchScreen> createState() =>
      _AdvancedSearchScreenState();
}

class _AdvancedSearchScreenState extends ConsumerState<AdvancedSearchScreen> {
  late final controller = AdvancedSearchController(
    analyticsService: AnalyticsService.I,
    queryableFields: ref.read(QueryableFields.provider),
    configChanges: ref.read(featureFlagsRepoProvider).onConfigChanged,
  );
  late final _searchableTypes = ref.read(SearchableTypes.provider);

  QueryableType get selectedQueryableType => controller.selectedQueryableType;

  @override
  void initState() {
    super.initState();
    final hasInitialQuery = widget.initialQuery != null;
    controller.trackOpen(
      hasInitialQuery: hasInitialQuery,
      isAutoExecuted: hasInitialQuery && widget.autoExecuteInitialQuery,
    );
    if (widget.initialQuery case final initialQuery?) {
      controller.changeQuery(initialQuery);
      if (widget.autoExecuteInitialQuery) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _execute(isAutoExecuted: true),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).advancedSearch;

    return Scaffold(
      appBar: AppBar(title: Text(texts.screen.title)),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(texts.screen.searchIn),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<QueryableType>(
                      key: AdvancedSearchScreenKeys.queryableTypeDropdown,
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                      isExpanded: true,
                      initialValue: selectedQueryableType,
                      items: AdvancedQueriesMetadata().allQueryables
                          .where(_searchableTypes.canSearch)
                          .map(
                            (t) => DropdownMenuItem(
                              key: AdvancedSearchScreenKeys.queryableTypeItem(
                                t,
                              ),
                              alignment: Alignment.center,
                              value: t,
                              child: Text(t.label),
                            ),
                          )
                          .toList(),
                      onChanged: _maybeChangeType,
                    ),
                  ),
                ],
              ),
              const Divider(),
              StreamBuilder<AdvancedQuery>(
                initialData: controller.query,
                stream: controller.queryStream,
                builder: (_, snapshot) {
                  final query = snapshot.requireData;

                  final canAddManyConditions =
                      query.logicalOperator != LogicalOperator.not;

                  return FiltersBuilder(
                    canAddManyFilters: canAddManyConditions,
                    queryableType: selectedQueryableType,
                    fields: controller.queryableFields,
                    searchableTypes: _searchableTypes,
                    filters: query.filters.toList(),
                    onChanged: controller.changeFilters,
                  );
                },
              ),
              const Divider(),
              StreamBuilder<AdvancedQuery>(
                stream: controller.queryStream,
                initialData: controller.query,
                builder: (_, orderByData) {
                  final query = orderByData.requireData;
                  final selectedQueryableType = query.queryableType;
                  final orderByStatements = query.orderBy;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: orderByStatements
                        .mapIndexed(
                          (i, orderBy) => OrderByWidget(
                            selectedQueryableType: selectedQueryableType,
                            fields: controller.queryableFields,
                            searchableTypes: _searchableTypes,
                            orderBy: orderBy,
                            onChanged: (newValue) =>
                                controller.replaceOrderBy(i, newValue),
                            onRemoved: () => controller.removeOrderByAt(i),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              ElevatedButton.icon(
                onPressed: _onAddOrderByStatement,
                icon: const Icon(Symbols.sort),
                label: Text(texts.screen.addOrderBy),
              ),
              const Divider(),
              AdvancedSearchLimitField(
                limitStream: controller.limitStream,
                onChangeLimit: _onChangeLimit,
                onClearLimit: controller.clearLimit,
              ),
              const Divider(),
              FilledButton.icon(
                key: AdvancedSearchScreenKeys.searchButton,
                onPressed: _execute,
                label: Text(texts.screen.search),
                icon: const Icon(Symbols.search),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _maybeChangeType(QueryableType? newType) {
    if (newType == null) return;

    controller.changeSelectedQueryableType(newType);
  }

  void _onAddOrderByStatement() {
    final orderableFields = controller.queryableFields.orderableOf(
      selectedQueryableType,
    );

    controller.addOrderBy(
      OrderBy(
        field: orderableFields.firstWhere(
          (f) => f != selectedQueryableType.keyField,
          orElse: () => orderableFields.first,
        ),
      ),
    );
  }

  void _onChangeLimit(int? newLimit) => controller.changeLimit(newLimit);

  Future<void> _execute({bool isAutoExecuted = false}) async {
    final databaseService = ref.read(databaseServiceProvider);
    final shareService = ref.read(shareServiceProvider);
    controller.trackQuerySubmit(isAutoExecuted: isAutoExecuted);
    final searchQuery = BehaviorSubject<String?>.seeded(null);
    final resultsSearchTracking = controller.trackResultsSearchesIn(
      searchQuery,
    );

    final paginatableStream = databaseService.advancedQueryParser
        .createPaginatableStream(controller.query, searchQuery);

    final viewableObjectListController = ViewableObjectListController(
      objectsPaginatableStream: paginatableStream,
      filterStream: paginatableStream.onLoadingChanged.switchMap(
        (isLoading) => isLoading ? searchQuery : Stream.value(null),
      ),
    );

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) {
          return ListSelectionHost(
            child: Scaffold(
              appBar: SelectionAwareAppBar(
                child: AppBar(
                  title: TitleSearchField(
                    searchStream: searchQuery,
                    title: Text(t.advancedSearch.results.title),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Symbols.share),
                      onPressed: () {
                        controller.trackQueryShare();
                        unawaited(
                          shareService.shareText(
                            base64Encode(
                              utf8.encode(
                                jsonEncode(controller.query.toJson()),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              body: ViewableObjectList(
                key: AdvancedSearchScreenKeys.resultsList,
                objectsController: viewableObjectListController,
                viewableObjectWidgetConfig: controller.orderBy.isNotEmpty
                    ? ViewableObjectWidgetConfig(
                        secondLineField: controller.orderBy.first.field,
                      )
                    : null,
              ),
              bottomNavigationBar: StreamBuilder<int?>(
                stream: viewableObjectListController.totalCountStream,
                builder: (context, snapshot) {
                  final totalCount = snapshot.data;

                  if (totalCount == null) return const SizedBox.shrink();

                  return BottomAppBar(
                    child: Text(
                      Translations.of(context).advancedSearch.results.count(
                        totalCount: totalCount,
                        typeLabel: controller.query.queryableType.label,
                      ),
                      key: AdvancedSearchScreenKeys.resultsCount,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );

    await resultsSearchTracking.cancel();
    await viewableObjectListController.dispose();
    await searchQuery.close();
  }

  @override
  void dispose() {
    unawaited(controller.dispose());
    super.dispose();
  }
}

abstract final class AdvancedSearchScreenKeys extends WidgetKeys {
  static const Key queryableTypeDropdown = ValueKey((
    AdvancedSearchScreenKeys,
    #queryableTypeDropdown,
  ));
  static const Key searchButton = ValueKey((
    AdvancedSearchScreenKeys,
    #searchButton,
  ));
  static const Key resultsCount = ValueKey((
    AdvancedSearchScreenKeys,
    #resultsCount,
  ));
  static const Key resultsList = ValueKey((
    AdvancedSearchScreenKeys,
    #resultsList,
  ));

  static Key queryableTypeItem(QueryableType type) =>
      ValueKey((AdvancedSearchScreenKeys, #queryableTypeItem, type.name));
}
