import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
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
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_card.dart';
import 'package:church_admin/src/features/families/domain/family_edit/family_edit_intent.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/history/domain/models/history_kind.dart';
import 'package:church_admin/src/features/history/domain/models/history_tracking.dart';
import 'package:church_admin/src/features/history/presentation/widgets/history_property.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/view_geodata_map.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/places/domain/models/address.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:church_admin/src/features/places/domain/street_edit/street_edit_intent.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ViewStreet extends ConsumerStatefulWidget {
  final Street? street;
  final String streetId;

  const ViewStreet({required this.streetId, this.street, super.key});

  @override
  ConsumerState<ViewStreet> createState() => _ViewStreetState();
}

class _ViewStreetState extends ConsumerState<ViewStreet> {
  late final _familiesController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .families
          .streamAll(
            where: Stream.value(
              [
                Filter(
                  FamilyFields().street.redirectTo(StreetFields().id),
                  PrimitiveOperator.eq,
                  widget.streetId,
                ),
              ],
            ),
            orderBy: _familiesArrangement.orderByStream,
            secondLineField: _familiesArrangement.secondLineFieldStream,
          ),
    ),
  );

  late final ListArrangementController _familiesArrangement;

  late final _storesController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .stores
          .streamAll(
            where: Stream.value(
              [
                Filter(
                  StoreFields().street.redirectTo(StreetFields().id),
                  PrimitiveOperator.eq,
                  widget.streetId,
                ),
              ],
            ),
            orderBy: _storesArrangement.orderByStream,
            secondLineField: _storesArrangement.secondLineFieldStream,
          ),
    ),
  );

  late final ListArrangementController _storesArrangement;

  late final _personsController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .persons
          .streamAll(
            where: Stream.value(
              [
                Filter(
                  PersonFields().street.redirectTo(StreetFields().id),
                  PrimitiveOperator.eq,
                  widget.streetId,
                ),
              ],
            ),
            orderBy: _personsArrangement.orderByStream,
            secondLineField: _personsArrangement.secondLineFieldStream,
          ),
    ),
  );

  late final ListArrangementController _personsArrangement;

  final Set<ViewableObjectListController> _controllersToDispose = {};

  late final viewableObjectService = ref.read(viewableObjectServiceProvider);

  late final stream = ref
      .read(databaseServiceProvider)
      .streets
      .streamSingleById(
        id: widget.streetId,
      );

  @override
  void initState() {
    super.initState();
    _familiesArrangement = ListArrangementController(
      preferences: ref.read(userPreferencesServiceProvider),
      type: AdvancedQueriesMetadata().family,
      defaultOrderBy: () => [
        OrderBy(field: FamilyFields().name),
      ],
    );
    _storesArrangement = ListArrangementController(
      preferences: ref.read(userPreferencesServiceProvider),
      type: AdvancedQueriesMetadata().store,
      defaultOrderBy: () => [
        OrderBy(field: StoreFields().name),
      ],
    );
    _personsArrangement = ListArrangementController(
      preferences: ref.read(userPreferencesServiceProvider),
      type: AdvancedQueriesMetadata().person,
      defaultOrderBy: () => [
        OrderBy(field: PersonFields().name),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final databaseService = ref.read(databaseServiceProvider);

    return ViewObjectDetails(
      objectId: widget.streetId,
      object: widget.street,
      objectStream: stream,
      tabsContentBuilders: {
        Family: (_) => OrderedViewableObjectList(
          arrangementController: _familiesArrangement,
          objectsController: _familiesController,
        ),
        Person: (_) => OrderedViewableObjectList(
          arrangementController: _personsArrangement,
          objectsController: _personsController,
        ),
        Store: (_) => OrderedViewableObjectList(
          arrangementController: _storesArrangement,
          objectsController: _storesController,
        ),
      },
      sliverPersistentHeaderDelegate: ChipTabBarPersistentHeaderDelegate(
        filtersWidget: TabAwareSortButton(onPressed: _showArrangementSheet),
        tabs: [
          (
            icon: viewableObjectService.getDefaultIconFor<Family>(),
            label: 'العائلات',
          ),
          (
            icon: viewableObjectService.getDefaultIconFor<Person>(),
            label: 'المخدومين',
          ),
          (
            icon: viewableObjectService.getDefaultIconFor<Store>(),
            label: 'المتاجر',
          ),
        ],
        viewableObjectService: ref.read(viewableObjectServiceProvider),
      ),
      detailsBuilder: (context, street) => SliverList(
        delegate: SliverChildListDelegate([
          if (street.line != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: FilledButton.tonalIcon(
                style: Theme.of(context).filledTonalButtonStyleWorkaround,
                label: const Text('الموقع على الخريطة'),
                icon: const Icon(Symbols.map),
                onPressed: () {
                  AnalyticsService.I.track(EntityMapShow(street));
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ViewGeodataMap(
                        initialGeomapOptions: GeomapOptions(
                          selectedStreets: {street},
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ListTile(
            title: const Text('المناطق التي يظهر بها'),
            subtitle: Wrap(
              children: [
                for (final a in street.areas ?? <Area>[]) ViewableObjectCard(a),
              ],
            ),
          ),
          HistoryProperty(
            name: 'أخر افتقاد',
            trackedAs: TrackedHistory(HistoryKind.visit, street),
            value: street.lastVisit?.time,
            getHistoryListController: () => ViewableObjectListController(
              objectsPaginatableStream: databaseService.history
                  .paginateVisitHistory<Street>(id: street.id),
            ),
            onRecordNow: () => databaseService.history.updateStreetLastVisit(
              streetId: widget.streetId,
              lastVisit: DateTime.now(),
            ),
          ),
          HistoryProperty(
            name: 'أخر تحديث للبيانات',
            trackedAs: TrackedHistory(HistoryKind.edit, street),
            value: street.lastEdit?.time,
            getHistoryListController: () => ViewableObjectListController(
              objectsPaginatableStream: databaseService.history
                  .paginateEditHistory<Street>(
                    id: street.id,
                  ),
            ),
          ),
        ]),
      ),
      editButtonBuilder: (context, street) => IconButton(
        tooltip: 'تعديل',
        onPressed: () => EditStreetRoute(
          intent: UpdateStreet(street: street),
        ).push(context),
        icon: const Icon(Symbols.edit),
      ),
      notFoundBuilder: (context) => Center(
        child: Text(
          'لم يتم العثور على الشارع',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      bottomNavBarBuilder: (_, tabController) => TabbedTotalCountLabel(
        tabController: tabController,
        unitByController: {
          _familiesController: 'عائلة',
          _personsController: 'مخدوم',
          _storesController: 'متجر',
        },
      ),
      floatingActionButtonBuilder: (context, tabController, street) =>
          SwitchingFAB.fromTabController(
            tabController: tabController,
            icons: const [
              Icon(Symbols.group_add),
              Icon(Symbols.person_add),
              Icon(Symbols.add_business),
            ],
            onTap: (newIndex) {
              if (newIndex == 0) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap(
                    street,
                    AnalyticsEntityType.family,
                    relation: EntityRelation.child,
                  ),
                );
                unawaited(
                  EditFamilyRoute(
                    intent: CreateFamilyAtAddress(
                      address: Address(street: street),
                    ),
                  ).push(context),
                );
              } else if (newIndex == 1) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap(
                    street,
                    AnalyticsEntityType.person,
                    relation: EntityRelation.child,
                  ),
                );
                unawaited(
                  EditPersonRoute(
                    intent: CreatePersonOnStreet(street: street),
                  ).push(context),
                );
              } else if (newIndex == 2) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap.unlinkedStore(street),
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
    _familiesArrangement.dispose();
    _storesArrangement.dispose();
    _personsArrangement.dispose();

    super.dispose();
  }
}
