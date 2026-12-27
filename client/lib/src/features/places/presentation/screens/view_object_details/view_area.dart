import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/switching_fab.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/analytics_entity_type.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/entity_relation.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/entity_kit/presentation/list_arrangement_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/view_object_details.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/chip_tab_bar_persistent_header_delegate.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/ordered_viewable_object_list.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/tab_aware_sort_button.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/tabbed_total_count_label.dart';
import 'package:church_admin/src/features/families/domain/family_edit/family_edit_intent.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/history/domain/models/history_kind.dart';
import 'package:church_admin/src/features/history/domain/models/history_tracking.dart';
import 'package:church_admin/src/features/history/presentation/widgets/history_property.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/view_geodata_map.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/places/domain/area_edit/area_edit_intent.dart';
import 'package:church_admin/src/features/places/domain/models/address.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:church_admin/src/features/places/domain/street_edit/street_edit_intent.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_users.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ViewArea extends ConsumerStatefulWidget {
  final Area? area;
  final String areaId;

  const ViewArea({required this.areaId, this.area, super.key});

  @override
  ConsumerState<ViewArea> createState() => _ViewAreaState();
}

class _ViewAreaState extends ConsumerState<ViewArea> {
  late final _streetsController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .streets
          .streamAll(
            where: Stream.value([
              Filter(
                StreetFields().areas.redirectTo(AreaFields().id),
                PrimitiveOperator.eq,
                widget.areaId,
              ),
            ]),
            orderBy: _streetsArrangement.orderByStream,
            secondLineField: _streetsArrangement.secondLineFieldStream,
          ),
    ),
  );

  late final _streetsArrangement = ListArrangementController(
    preferences: ref.read(userPreferencesServiceProvider),
    type: AdvancedQueriesMetadata().street,
    defaultOrderBy: () => [
      OrderBy(field: StreetFields().name),
    ],
  );

  late final _familiesController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .families
          .streamAll(
            where: Stream.value([
              Filter(
                FamilyFields().area.redirectTo(AreaFields().id),
                PrimitiveOperator.eq,
                widget.areaId,
              ),
            ]),
            orderBy: _familiesArrangement.orderByStream,
            secondLineField: _familiesArrangement.secondLineFieldStream,
          ),
    ),
  );

  late final _familiesArrangement = ListArrangementController(
    preferences: ref.read(userPreferencesServiceProvider),
    type: AdvancedQueriesMetadata().family,
    defaultOrderBy: () => [OrderBy(field: FamilyFields().name)],
  );

  late final _storesController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .stores
          .streamAll(
            where: Stream.value([
              Filter(
                StoreFields().area.redirectTo(AreaFields().id),
                PrimitiveOperator.eq,
                widget.areaId,
              ),
            ]),
            orderBy: _storesArrangement.orderByStream,
            secondLineField: _storesArrangement.secondLineFieldStream,
          ),
    ),
  );

  late final _storesArrangement = ListArrangementController(
    preferences: ref.read(userPreferencesServiceProvider),
    type: AdvancedQueriesMetadata().store,
    defaultOrderBy: () => [
      OrderBy(field: StoreFields().name),
    ],
  );

  late final _personsController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .persons
          .streamAll(
            where: Stream.value([
              Filter(
                PersonFields().area.redirectTo(AreaFields().id),
                PrimitiveOperator.eq,
                widget.areaId,
              ),
            ]),
            orderBy: _personsArrangement.orderByStream,
            secondLineField: _personsArrangement.secondLineFieldStream,
          ),
    ),
  );

  late final _personsArrangement = ListArrangementController(
    preferences: ref.read(userPreferencesServiceProvider),
    type: AdvancedQueriesMetadata().person,
    defaultOrderBy: () => [
      OrderBy(field: PersonFields().name),
    ],
  );

  final Set<ViewableObjectListController> _controllersToDispose = {};

  late final Stream<Area?> stream = ref
      .read(databaseServiceProvider)
      .areas
      .streamSingleById(
        id: widget.areaId,
      );

  late final viewableObjectService = ref.read(viewableObjectServiceProvider);

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).places;
    final databaseService = ref.read(databaseServiceProvider);
    final streetsArrangement = _streetsArrangement;
    final familiesArrangement = _familiesArrangement;
    final storesArrangement = _storesArrangement;
    final personsArrangement = _personsArrangement;

    return ViewObjectDetails<Area>(
      objectId: widget.areaId,
      object: widget.area,
      objectStream: stream,
      tabsContentBuilders: {
        Street: (_) => OrderedViewableObjectList(
          arrangementController: streetsArrangement,
          objectsController: _streetsController,
        ),
        Family: (_) => OrderedViewableObjectList(
          arrangementController: familiesArrangement,
          objectsController: _familiesController,
        ),
        Person: (_) => OrderedViewableObjectList(
          arrangementController: personsArrangement,
          objectsController: _personsController,
        ),
        Store: (_) => OrderedViewableObjectList(
          arrangementController: storesArrangement,
          objectsController: _storesController,
        ),
      },
      sliverPersistentHeaderDelegate: ChipTabBarPersistentHeaderDelegate(
        filtersWidget: TabAwareSortButton(onPressed: _showArrangementSheet),
        tabs: [
          (
            icon: viewableObjectService.getDefaultIconFor<Street>(),
            label: texts.placeTabs.streets,
          ),
          (
            icon: viewableObjectService.getDefaultIconFor<Family>(),
            label: texts.placeTabs.families,
          ),
          (
            icon: viewableObjectService.getDefaultIconFor<Person>(),
            label: texts.placeTabs.persons,
          ),
          (
            icon: viewableObjectService.getDefaultIconFor<Store>(),
            label: texts.placeTabs.stores,
          ),
        ],
        viewableObjectService: ref.read(viewableObjectServiceProvider),
      ),
      detailsBuilder: (context, area) => SliverList(
        delegate: SliverChildListDelegate([
          if (area.bounds != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: FilledButton.icon(
                label: Text(texts.placeDetails.locationOnMap),
                icon: const Icon(Symbols.map),
                onPressed: () {
                  AnalyticsService.I.track(EntityMapShow(area));
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ViewGeodataMap(
                        initialGeomapOptions: GeomapOptions(
                          selectedAreas: {area},
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          HistoryProperty(
            name: texts.placeDetails.lastVisit,
            trackedAs: TrackedHistory(HistoryKind.visit, area),
            value: area.lastVisit?.time,
            getHistoryListController: () => ViewableObjectListController(
              objectsPaginatableStream: databaseService.history
                  .paginateVisitHistory<Area>(
                    id: area.id,
                  ),
            ),
          ),
          HistoryProperty(
            name: texts.placeDetails.lastEdit,
            trackedAs: TrackedHistory(HistoryKind.edit, area),
            value: area.lastEdit?.time,
            getHistoryListController: () => ViewableObjectListController(
              objectsPaginatableStream: databaseService.history
                  .paginateEditHistory<Area>(
                    id: area.id,
                  ),
            ),
          ),
          ListTile(
            title: Text(texts.viewArea.responsibleServants),
            subtitle: switch (area.adminUsers) {
              final adminUsers? when adminUsers.isNotEmpty => AdminUsers(
                users: adminUsers,
              ),
              _ => Text(texts.viewArea.noServants),
            },
          ),
        ]),
      ),
      editButtonBuilder: (context, area) => IconButton(
        tooltip: texts.placeDetails.edit,
        onPressed: () =>
            EditAreaRoute(intent: UpdateArea(area: area)).push(context),
        icon: const Icon(Symbols.edit),
      ),
      notFoundBuilder: (context) => Center(
        child: Text(
          texts.viewArea.notFound,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      bottomNavBarBuilder: (_, tabController) => TabbedTotalCountLabel(
        tabController: tabController,
        unitByController: {
          _streetsController: texts.placeUnits.street,
          _familiesController: texts.placeUnits.family,
          _personsController: texts.placeUnits.person,
          _storesController: texts.placeUnits.store,
        },
      ),
      floatingActionButtonBuilder: (context, tabController, area) =>
          SwitchingFAB.fromTabController(
            tabController: tabController,
            icons: const [
              Icon(Symbols.add_road),
              Icon(Symbols.group_add),
              Icon(Symbols.person_add),
              Icon(Symbols.add_business),
            ],
            onTap: (newIndex) {
              if (newIndex == 0) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap(
                    area,
                    AnalyticsEntityType.street,
                    relation: EntityRelation.child,
                  ),
                );
                unawaited(
                  EditStreetRoute(
                    intent: CreateStreetInArea(area: area),
                  ).push(context),
                );
              } else if (newIndex == 1) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap(
                    area,
                    AnalyticsEntityType.family,
                    relation: EntityRelation.child,
                  ),
                );
                unawaited(
                  EditFamilyRoute(
                    intent: CreateFamilyAtAddress(address: Address(area: area)),
                  ).push(context),
                );
              } else if (newIndex == 2) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap(
                    area,
                    AnalyticsEntityType.person,
                    relation: EntityRelation.child,
                  ),
                );
                unawaited(
                  EditPersonRoute(
                    intent: CreatePersonInArea(area: area),
                  ).push(context),
                );
              } else if (newIndex == 3) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap.unlinkedStore(area),
                );
                unawaited(
                  const EditStoreRoute().push(context),
                );
              }
            },
          ),
    );
  }

  Future<void> _showArrangementSheet(int currentTabIndex) async {
    final arrangementController = [
      _streetsArrangement,
      _familiesArrangement,
      _personsArrangement,
      _storesArrangement,
    ][currentTabIndex];

    await arrangementController.edit(context);
  }

  ViewableObjectListController<T>
  _ensureWillDispose<T extends ViewableWithIDAndImage>(
    ViewableObjectListController<T> controller,
  ) {
    _controllersToDispose.add(controller);

    return controller;
  }

  @override
  void dispose() {
    unawaited(Future.wait(_controllersToDispose.map((e) => e.dispose())));
    _streetsArrangement.dispose();
    _familiesArrangement.dispose();
    _personsArrangement.dispose();
    _storesArrangement.dispose();

    super.dispose();
  }
}
