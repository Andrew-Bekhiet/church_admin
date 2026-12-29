import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database/diff.dart';
import 'package:church_admin/src/core/services/database/iterable_difference_result.dart';
import 'package:church_admin/src/core/widgets/title_search_field.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_cubit.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_admin_scope.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/edit_user_admin_scope_widget.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

class EditAdminOnDataWidget extends ConsumerWidget {
  final List<AdminOnData> adminOn;
  final User? caller;
  final void Function(List<AdminOnData>) onAdminOnChanged;

  const EditAdminOnDataWidget({
    required this.adminOn,
    required this.caller,
    required this.onAdminOnChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card.outlined(
          color: theme.colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: theme.colorScheme.outline),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: adminOn
                  .map(UserAdminScope.fromAdminOnData)
                  .mapIndexed(
                    (index, userAdminScope) => EditUserAdminScopeWidget(
                      userAdminScope: userAdminScope,
                      canGiveAttendanceExport:
                          caller?.canGiveAttendanceExportOn(userAdminScope) ??
                          false,
                      onDuplicate: userAdminScope.object is Service
                          ? () => onAdminOnChanged([
                              ...adminOn,
                              userAdminScope.toAdminOnData(permissionId: ''),
                            ])
                          : null,
                      onChanged: (newUserAdminScope) => onAdminOnChanged(
                        adminOn
                            .mapIndexed(
                              (i, a) => i == index
                                  ? newUserAdminScope.toAdminOnData(
                                      permissionId: a.permissionId,
                                    )
                                  : a,
                            )
                            .toList(),
                      ),
                      onDelete: () => onAdminOnChanged(
                        adminOn.whereIndexed((i, _) => i != index).toList(),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: ElevatedButton.icon(
            key: EditAdminOnDataWidgetKeys.addScopeButton,
            icon: const Icon(Symbols.add),
            label: Text(
              Translations.of(context).userManagement.editAdminOnData.add,
            ),
            onPressed: () => _showAddAdminOnDialog(context, ref),
          ),
        ),
      ],
    );
  }

  Future<void> _showAddAdminOnDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final texts = Translations.of(context).userManagement;
    final viewableObjectService = ref.read(viewableObjectServiceProvider);
    final databaseService = ref.read(databaseServiceProvider);

    final search = BehaviorSubject<String?>.seeded(null);

    final existingAreas = adminOn.map((a) => a.area).nonNulls.toList();
    final existingServices = adminOn.map((a) => a.service).nonNulls.toList();
    final existingGroups = adminOn.map((a) => a.group).nonNulls.toList();

    final restrictToCallerScopes = caller?.permissions.manageAllUsers != true;
    final callerAdminOn = caller?.adminOn ?? [];
    final allowedAreaIds = callerAdminOn
        .where((a) => a.areaAdminOnUsers ?? false)
        .map((a) => a.area?.id)
        .nonNulls
        .toList();
    final allowedServiceIds = callerAdminOn
        .where((a) => a.serviceAdminOnUsers ?? false)
        .map((a) => a.service?.id)
        .nonNulls
        .toList();
    final allowedGroupIds = callerAdminOn
        .where((a) => a.groupAdminOnUsers ?? false)
        .map((a) => a.group?.id)
        .nonNulls
        .toList();

    final areasSelection = ListSelectionCubit.alwaysActive(existingAreas);
    final servicesSelection = ListSelectionCubit.alwaysActive(existingServices);
    final groupsSelection = ListSelectionCubit.alwaysActive(existingGroups);

    final result = await Navigator.of(context)
        .push<({Set<Area> areas, Set<Service> services, Set<Group> groups})>(
          MaterialPageRoute(
            builder: (context) => DefaultTabController(
              length: 3,
              child: Scaffold(
                appBar: AppBar(
                  title: TitleSearchField(
                    searchStream: search,
                    title: Text(texts.editAdminOnData.add),
                  ),
                  bottom: TabBar(
                    tabs: [
                      Tab(
                        icon: Icon(
                          viewableObjectService.getDefaultIconFor<Area>(),
                        ),
                        text: texts.editAdminOnData.tabAreas,
                      ),
                      Tab(
                        key: EditAdminOnDataWidgetKeys.servicesTab,
                        icon: Icon(
                          viewableObjectService.getDefaultIconFor<Service>(),
                        ),
                        text: texts.editAdminOnData.tabServices,
                      ),
                      Tab(
                        icon: Icon(
                          viewableObjectService.getDefaultIconFor<Group>(),
                        ),
                        text: texts.editAdminOnData.tabGroups,
                      ),
                    ],
                  ),
                ),
                body: TabBarView(
                  children: [
                    ViewableObjectList<Area>(
                      selection: areasSelection,
                      objectsController: ViewableObjectListController(
                        filterStream: search,
                        objectsPaginatableStream: databaseService.areas
                            .streamAll(
                              searchQuery: search,
                              where: restrictToCallerScopes
                                  ? Stream.value([
                                      Filter(
                                        AreaFields().id,
                                        MultiSelectOperator.anyOf,
                                        allowedAreaIds,
                                      ),
                                    ])
                                  : null,
                            ),
                      ),
                    ),
                    ViewableObjectList<Service>(
                      selection: servicesSelection,
                      objectsController: ViewableObjectListController(
                        filterStream: search,
                        objectsPaginatableStream: databaseService.services
                            .streamAll(
                              searchQuery: search,
                              where: restrictToCallerScopes
                                  ? Stream.value([
                                      Filter(
                                        ServiceFields().id,
                                        MultiSelectOperator.anyOf,
                                        allowedServiceIds,
                                      ),
                                    ])
                                  : null,
                            ),
                      ),
                    ),
                    ViewableObjectList<Group>(
                      selection: groupsSelection,
                      objectsController: ViewableObjectListController(
                        filterStream: search,
                        objectsPaginatableStream: databaseService.groups
                            .streamAll(
                              searchQuery: search,
                              where: restrictToCallerScopes
                                  ? Stream.value([
                                      Filter(
                                        GroupFields().id,
                                        MultiSelectOperator.anyOf,
                                        allowedGroupIds,
                                      ),
                                    ])
                                  : null,
                            ),
                      ),
                    ),
                  ],
                ),
                floatingActionButton: FloatingActionButton(
                  key: EditAdminOnDataWidgetKeys.confirmScopesButton,
                  onPressed: () => Navigator.of(context).pop((
                    areas: areasSelection.state.selectedOfType<Area>(),
                    services: servicesSelection.state.selectedOfType<Service>(),
                    groups: groupsSelection.state.selectedOfType<Group>(),
                  )),
                  child: const Icon(Symbols.save),
                ),
              ),
            ),
          ),
        );

    await Future.wait([
      areasSelection.close(),
      servicesSelection.close(),
      groupsSelection.close(),
      search.close(),
    ]);

    if (result == null) return;

    final areasDiff = diff(existingAreas.toSet(), result.areas);
    final servicesDiff = diff(existingServices.toSet(), result.services);
    final groupsDiff = diff(existingGroups.toSet(), result.groups);

    _maybeTrackScopesApply(areasDiff, servicesDiff, groupsDiff);

    onAdminOnChanged([
      ...adminOn.where(
        (a) =>
            !areasDiff.removed.contains(a.area) &&
            !servicesDiff.removed.contains(a.service) &&
            !groupsDiff.removed.contains(a.group),
      ),
      for (final area in areasDiff.added)
        AdminOnData(permissionId: '', area: area),
      for (final service in servicesDiff.added)
        AdminOnData(permissionId: '', service: service),
      for (final group in groupsDiff.added)
        AdminOnData(permissionId: '', group: group),
    ]);
  }

  void _maybeTrackScopesApply(
    IterableDifferenceResult<Area> areasDiff,
    IterableDifferenceResult<Service> servicesDiff,
    IterableDifferenceResult<Group> groupsDiff,
  ) {
    final isChanged = [
      areasDiff,
      servicesDiff,
      groupsDiff,
    ].any((diff) => diff.added.isNotEmpty || diff.removed.isNotEmpty);
    if (!isChanged) return;

    AnalyticsService.I.track(
      AdminScopesApply(
        addedAreaCount: areasDiff.added.length,
        removedAreaCount: areasDiff.removed.length,
        addedServiceCount: servicesDiff.added.length,
        removedServiceCount: servicesDiff.removed.length,
        addedGroupCount: groupsDiff.added.length,
        removedGroupCount: groupsDiff.removed.length,
      ),
    );
  }
}

abstract final class EditAdminOnDataWidgetKeys extends WidgetKeys {
  static const Key addScopeButton = ValueKey((
    EditAdminOnDataWidgetKeys,
    #addScopeButton,
  ));
  static const Key servicesTab = ValueKey((
    EditAdminOnDataWidgetKeys,
    #servicesTab,
  ));
  static const Key confirmScopesButton = ValueKey((
    EditAdminOnDataWidgetKeys,
    #confirmScopesButton,
  ));
}
