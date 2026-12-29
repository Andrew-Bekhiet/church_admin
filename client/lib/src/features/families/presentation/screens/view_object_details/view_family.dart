import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/switching_fab.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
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
import 'package:church_admin/src/features/families/domain/models/person_type.dart';
import 'package:church_admin/src/features/families/domain/models/relationships/families_families.dart';
import 'package:church_admin/src/features/families/presentation/widgets/family_details_list.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/store_edit/store_edit_intent.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ViewFamily extends ConsumerStatefulWidget {
  final Family? family;
  final String familyId;

  const ViewFamily({required this.familyId, this.family, super.key});

  @override
  ConsumerState<ViewFamily> createState() => _ViewFamilyState();
}

class _ViewFamilyState extends ConsumerState<ViewFamily> {
  late final _personsController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .persons
          .streamAll(
            where: Stream.value(
              [
                Filter(
                  PersonFields().family.redirectTo(FamilyFields().id),
                  PrimitiveOperator.eq,
                  widget.familyId,
                ),
              ],
            ),
            orderBy: _personsArrangement.orderByStream,
            secondLineField: _personsArrangement.secondLineFieldStream,
          ),
    ),
  );

  late final _personsArrangement = ListArrangementController(
    preferences: ref.read(userPreferencesServiceProvider),
    type: AdvancedQueriesMetadata().person,
    defaultOrderBy: () => [
      OrderBy(
        field: PersonFields().personType.redirectTo(
          PersonTypeFields().isFamilyAdmin,
        ),
        value: OrderByValue.desc,
      ),
      OrderBy(
        field: PersonFields().personType.redirectTo(PersonTypeFields().order),
      ),
    ],
  );

  late final _childrenFamiliesController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .families
          .streamAll(
            where: Stream.value(
              [
                Filter(
                  FamilyFields().parentsRel.redirectTo(
                    FamiliesFamiliesFields().parentFamilyId,
                  ),
                  PrimitiveOperator.eq,
                  widget.familyId,
                ),
              ],
            ),
            orderBy: _childrenFamiliesArrangement.orderByStream,
            secondLineField: _childrenFamiliesArrangement.secondLineFieldStream,
          ),
    ),
  );

  late final _childrenFamiliesArrangement = ListArrangementController(
    preferences: ref.read(userPreferencesServiceProvider),
    type: AdvancedQueriesMetadata().family,
    defaultOrderBy: () => [
      OrderBy(field: FamilyFields().name),
    ],
  );

  late final _parentFamiliesController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .families
          .streamAll(
            where: Stream.value(
              [
                Filter(
                  FamilyFields().childrenRel.redirectTo(
                    FamiliesFamiliesFields().childFamilyId,
                  ),
                  PrimitiveOperator.eq,
                  widget.familyId,
                ),
              ],
            ),
            orderBy: _parentFamiliesArrangement.orderByStream,
            secondLineField: _parentFamiliesArrangement.secondLineFieldStream,
          ),
    ),
  );

  late final _parentFamiliesArrangement = ListArrangementController(
    preferences: ref.read(userPreferencesServiceProvider),
    type: AdvancedQueriesMetadata().family,
    defaultOrderBy: () => [
      OrderBy(field: FamilyFields().name),
    ],
  );

  late final _storesController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .stores
          .streamAll(
            where: Stream.value(
              [
                Filter(
                  StoreFields().family.redirectTo(FamilyFields().id),
                  PrimitiveOperator.eq,
                  widget.familyId,
                ),
              ],
            ),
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

  final Set<ViewableObjectListController> _controllersToDispose = {};

  late final viewableObjectService = ref.read(viewableObjectServiceProvider);

  late final stream = ref
      .read(databaseServiceProvider)
      .families
      .streamSingleById(
        id: widget.familyId,
      );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).families;
    final personsArrangement = _personsArrangement;
    final childrenFamiliesArrangement = _childrenFamiliesArrangement;
    final parentFamiliesArrangement = _parentFamiliesArrangement;
    final storesArrangement = _storesArrangement;

    return ViewObjectDetails<Family>(
      objectId: widget.familyId,
      object: widget.family,
      objectStream: stream,
      tabsContentBuilders: {
        Person: (_) => OrderedViewableObjectList(
          arrangementController: personsArrangement,
          objectsController: _personsController,
        ),
        _ChildrenFamily: (_) => OrderedViewableObjectList(
          arrangementController: childrenFamiliesArrangement,
          objectsController: _childrenFamiliesController,
        ),
        _ParentFamily: (_) => OrderedViewableObjectList(
          arrangementController: parentFamiliesArrangement,
          objectsController: _parentFamiliesController,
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
            label: texts.view.personsTab,
            icon: viewableObjectService.getDefaultIconFor<Person>(),
          ),
          (
            label: texts.view.childrenTab,
            icon: viewableObjectService.getDefaultIconFor<Family>(),
          ),
          (
            label: texts.view.parentsTab,
            icon: viewableObjectService.getDefaultIconFor<Family>(),
          ),
          (
            label: texts.view.storesTab,
            icon: viewableObjectService.getDefaultIconFor<Store>(),
          ),
        ],
        viewableObjectService: ref.read(viewableObjectServiceProvider),
      ),
      detailsBuilder: (_, family) => FamilyDetailsList(family: family),
      notFoundBuilder: (context) => Center(
        child: Text(
          texts.view.notFound,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      editButtonBuilder: (context, family) => IconButton(
        tooltip: texts.view.editTooltip,
        onPressed: () => EditFamilyRoute(
          intent: UpdateFamily(family: family),
        ).push(context),
        icon: const Icon(Symbols.edit),
      ),
      bottomNavBarBuilder: (_, tabController) => TabbedTotalCountLabel(
        tabController: tabController,
        unitByController: {
          _personsController: texts.view.personUnit,
          _childrenFamiliesController: texts.view.childrenUnit,
          _parentFamiliesController: texts.view.parentsUnit,
          _storesController: texts.view.storeUnit,
        },
      ),
      floatingActionButtonBuilder: (context, tabController, family) =>
          SwitchingFAB.fromTabController(
            key: ViewFamilyKeys.addToCurrentTabButton,
            tabController: tabController,
            icons: const [
              Icon(Symbols.person_add),
              Icon(Symbols.group_add),
              Icon(Symbols.group_add),
              Icon(Symbols.add_business),
            ],
            onTap: (newIndex) {
              if (newIndex == 0) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap(
                    family,
                    AnalyticsEntityType.person,
                    relation: EntityRelation.member,
                  ),
                );
                unawaited(
                  EditPersonRoute(
                    intent: CreatePersonInFamily(family: family),
                  ).push(context),
                );
              } else if (newIndex == 1) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap(
                    family,
                    AnalyticsEntityType.family,
                    relation: EntityRelation.child,
                  ),
                );
                unawaited(
                  EditFamilyRoute(
                    intent: CreateChildFamilyOf(parent: family),
                  ).push(context),
                );
              } else if (newIndex == 2) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap(
                    family,
                    AnalyticsEntityType.family,
                    relation: EntityRelation.parent,
                  ),
                );
                unawaited(
                  EditFamilyRoute(
                    intent: CreateParentFamilyOf(child: family),
                  ).push(context),
                );
              } else if (newIndex == 3) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap(
                    family,
                    AnalyticsEntityType.store,
                    relation: EntityRelation.owned,
                  ),
                );
                unawaited(
                  EditStoreRoute(
                    intent: CreateStoreOfFamily(family: family),
                  ).push(context),
                );
              }
            },
          ),
    );
  }

  Future<void> _showArrangementSheet(int currentTabIndex) async {
    final arrangementController = [
      _personsArrangement,
      _childrenFamiliesArrangement,
      _parentFamiliesArrangement,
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
    _personsArrangement.dispose();
    _childrenFamiliesArrangement.dispose();
    _parentFamiliesArrangement.dispose();
    _storesArrangement.dispose();

    super.dispose();
  }
}

abstract final class _ChildrenFamily {}

abstract final class _ParentFamily {}

abstract final class ViewFamilyKeys extends WidgetKeys {
  static const Key addToCurrentTabButton = ValueKey((
    ViewFamilyKeys,
    #addToCurrentTabButton,
  ));
}
