import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/copied_entity_property.dart';
import 'package:church_admin/src/features/entity_kit/presentation/list_arrangement_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/view_object_details.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/chip_tab_bar_persistent_header_delegate.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/copiable_property_widget.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/ordered_viewable_object_list.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_card.dart';
import 'package:church_admin/src/features/history/domain/models/history_kind.dart';
import 'package:church_admin/src/features/history/domain/models/history_tracking.dart';
import 'package:church_admin/src/features/history/presentation/widgets/history_property.dart';
import 'package:church_admin/src/features/maps/domain/models/geomap_options.dart';
import 'package:church_admin/src/features/maps/presentation/widgets/view_geodata_map.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/store_edit/store_edit_intent.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ViewStore extends ConsumerStatefulWidget {
  final Store? store;
  final String storeId;

  const ViewStore({required this.storeId, this.store, super.key});

  @override
  ConsumerState<ViewStore> createState() => _ViewStoreState();
}

class _ViewStoreState extends ConsumerState<ViewStore> {
  late final _databaseService = ref.read(databaseServiceProvider);
  late final _personsController = ViewableObjectListController(
    objectsPaginatableStream: _databaseService.persons.streamAll(
      where: Stream.value(
        [
          Filter(
            PersonFields().store.redirectTo(StoreFields().id),
            PrimitiveOperator.eq,
            widget.storeId,
          ),
        ],
      ),
      orderBy: _personsArrangement.orderByStream,
      secondLineField: _personsArrangement.secondLineFieldStream,
    ),
  );

  late final _personsArrangement = ListArrangementController(
    preferences: ref.read(userPreferencesServiceProvider),
    type: AdvancedQueriesMetadata().person,
    defaultOrderBy: () => [
      OrderBy(field: PersonFields().name),
    ],
  );

  late final viewableObjectService = ref.read(viewableObjectServiceProvider);

  late final stream = ref
      .read(databaseServiceProvider)
      .stores
      .streamSingleById(
        id: widget.storeId,
      );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).places;
    final databaseService = _databaseService;
    final personsArrangement = _personsArrangement;

    return ViewObjectDetails(
      objectId: widget.storeId,
      object: widget.store,
      objectStream: stream,
      tabsContentBuilders: {
        Person: (_) => OrderedViewableObjectList(
          arrangementController: personsArrangement,
          objectsController: _personsController,
        ),
      },
      sliverPersistentHeaderDelegate: ChipTabBarPersistentHeaderDelegate(
        filtersWidget: Builder(
          builder: (_) => IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            icon: const Icon(Symbols.sort),
            onPressed: _showArrangementSheet,
          ),
        ),
        tabs: [
          (
            label: texts.placeTabs.persons,
            icon: viewableObjectService.getDefaultIconFor<Person>(),
          ),
        ],
        viewableObjectService: ref.read(viewableObjectServiceProvider),
      ),
      notFoundBuilder: (context) => Center(
        child: Text(
          texts.viewStore.notFound,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      editButtonBuilder: (context, store) => IconButton(
        tooltip: texts.placeDetails.edit,
        onPressed: () => EditStoreRoute(
          intent: UpdateStore(store: store),
        ).push(context),
        icon: const Icon(Symbols.edit),
      ),
      detailsBuilder: (context, store) => SliverList(
        delegate: SliverChildListDelegate([
          CopiablePropertyWidget(
            texts.viewStore.addressAndLocation,
            store.address?.toString(),
            onCopied: () => AnalyticsService.I.track(
              const EntityPropertyCopy(CopiedEntityProperty.address),
            ),
            additionalOptions: [
              if (store.geolocation != null)
                IconButton(
                  icon: const Icon(Symbols.map),
                  onPressed: () {
                    AnalyticsService.I.track(EntityMapShow(store));
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ViewGeodataMap(
                          initialGeomapOptions: GeomapOptions(
                            selectedStores: {store},
                          ),
                        ),
                      ),
                    );
                  },
                  tooltip: texts.viewStore.showOnMap,
                ),
            ],
          ),
          ListTile(
            title: Text(texts.viewStore.area),
            subtitle: switch (store.address?.area) {
              final area? => ViewableObjectCard(area),
              null => null,
            },
          ),
          ListTile(
            title: Text(texts.viewStore.street),
            subtitle: switch (store.address?.street) {
              final street? => ViewableObjectCard(street),
              null => null,
            },
          ),
          ListTile(
            title: Text(texts.viewStore.responsibleFamily),
            subtitle: switch (store.family) {
              final family? => Align(
                alignment: AlignmentDirectional.centerStart,
                child: ViewableObjectCard(family),
              ),
              null => Text(texts.viewStore.noResponsibleFamily),
            },
          ),
          HistoryProperty(
            name: texts.placeDetails.lastEdit,
            trackedAs: TrackedHistory(HistoryKind.edit, store),
            value: store.lastEdit?.time,
            getHistoryListController: () => ViewableObjectListController(
              objectsPaginatableStream: databaseService.history
                  .paginateEditHistory<Store>(
                    id: store.id,
                  ),
            ),
          ),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }

  Future<void> _showArrangementSheet() async {
    await _personsArrangement.edit(context);
  }

  @override
  void dispose() {
    unawaited(_personsController.dispose());
    _personsArrangement.dispose();

    super.dispose();
  }
}
