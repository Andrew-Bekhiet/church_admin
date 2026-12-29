import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/switching_fab.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/attendance/domain/attendance_record_rights.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/analytics_entity_type.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/entity_relation.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_list_type.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/entity_kit/presentation/list_arrangement_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/view_object_details.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/chip_tab_bar_persistent_header_delegate.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/ordered_viewable_object_list.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/tab_aware_sort_button.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/tabbed_total_count_label.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_card.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/history/domain/models/history_kind.dart';
import 'package:church_admin/src/features/history/domain/models/history_tracking.dart';
import 'package:church_admin/src/features/history/presentation/widgets/history_property.dart';
import 'package:church_admin/src/features/meetings/domain/class_edit/class_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/group_edit/group_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/service_edit/service_edit_intent.dart';
import 'package:church_admin/src/features/meetings/presentation/utils/open_roster_label.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/relationships/persons_services.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ViewService extends ConsumerStatefulWidget {
  final Service? service;
  final String serviceId;

  const ViewService({
    required this.serviceId,
    this.service,
    super.key,
  });

  @override
  ConsumerState<ViewService> createState() => _ViewServiceState();
}

class _ViewServiceState extends ConsumerState<ViewService> {
  late final _classesController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .classes
          .streamAll(
            where: Stream.value(
              [
                Filter(
                  ClassFields().service.redirectTo(ServiceFields().id),
                  PrimitiveOperator.eq,
                  widget.serviceId,
                ),
              ],
            ),
            orderBy: _classesArrangement.orderByStream,
            secondLineField: _classesArrangement.secondLineFieldStream,
          ),
    ),
  );

  late final _classesArrangement = ListArrangementController(
    preferences: ref.read(userPreferencesServiceProvider),
    type: AdvancedQueriesMetadata().$class,
    defaultOrderBy: () => [
      OrderBy(field: ClassFields().studyYear),
      OrderBy(field: ClassFields().name),
    ],
  );

  late final _groupsController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .groups
          .streamAll(
            where: Stream.value(
              [
                Filter(
                  GroupFields().service.redirectTo(ServiceFields().id),
                  PrimitiveOperator.eq,
                  widget.serviceId,
                ),
              ],
            ),
            orderBy: _groupsArrangement.orderByStream,
            secondLineField: _groupsArrangement.secondLineFieldStream,
          ),
    ),
  );

  late final _groupsArrangement = ListArrangementController(
    preferences: ref.read(userPreferencesServiceProvider),
    type: AdvancedQueriesMetadata().group,
    defaultOrderBy: () => [
      OrderBy(field: GroupFields().name),
    ],
  );

  late final _personsController = _ensureWillDispose(
    ViewableObjectListController(
      objectsPaginatableStream: ref
          .read(databaseServiceProvider)
          .persons
          .streamAll(
            where: Stream.value(
              [
                Filter(
                  PersonFields().servicesRel.redirectTo(
                    PersonsServicesFields().serviceId,
                  ),
                  PrimitiveOperator.eq,
                  widget.serviceId,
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
    inServiceContext: true,
    defaultOrderBy: () => [
      OrderBy(field: PersonFields().studyYear),
      OrderBy(field: PersonFields().name),
    ],
  );

  final Set<ViewableObjectListController> _controllersToDispose = {};

  late final viewableObjectService = ref.read(viewableObjectServiceProvider);

  late final stream = ref
      .read(databaseServiceProvider)
      .services
      .streamSingleById(
        id: widget.serviceId,
      );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings;
    final databaseService = ref.read(databaseServiceProvider);
    final classesArrangement = _classesArrangement;
    final groupsArrangement = _groupsArrangement;
    final personsArrangement = _personsArrangement;

    return ViewObjectDetails(
      objectId: widget.serviceId,
      object: widget.service,
      objectStream: stream,
      detailsBuilder: (context, service) => SliverList(
        delegate: SliverChildListDelegate(
          [
            HistoryProperty(
              name: texts.meetingDetails.lastDataUpdate,
              trackedAs: TrackedHistory(HistoryKind.edit, service),
              value: service.lastEdit?.time,
              getHistoryListController: () => ViewableObjectListController(
                objectsPaginatableStream: databaseService.history
                    .paginateEditHistory<Service>(id: service.id),
              ),
            ),
            if ([
                  ?service.defaultMeeting,
                  ...?service.meetings,
                ].firstWhereOrNull((m) => !m.isArchived)
                case final defaultMeeting?)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FilledButton.icon(
                  key: ViewServiceKeys.openRosterButton,
                  style: Theme.of(context).largeFilledButtonStyle,
                  icon: const Icon(Symbols.productivity),
                  label: Text(
                    AttendanceRecordRights.resolve(
                      user: ref.read(authBlocProvider).currentUserData,
                      meeting: defaultMeeting,
                    ).openRosterLabelIn(Translations.of(context)),
                  ),
                  onPressed: () {
                    AnalyticsService.I.track(
                      EntityAttendanceRecordOpen(service),
                    );
                    unawaited(
                      RecordAttendanceRoute(
                        meeting: defaultMeeting,
                      ).push(context),
                    );
                  },
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FilledButton.icon(
                style: Theme.of(context).largeFilledButtonStyle,
                icon: const Icon(Symbols.query_stats),
                label: Text(texts.viewService.statistics),
                onPressed: () {
                  AnalyticsService.I.track(EntityStatisticsOpen(service));
                  unawaited(
                    MeetingsAnalysisRoute(
                      title: texts.meetingDetails.statisticsTitle(
                        name: service.name,
                      ),
                      initialRangePreset: PastQuarterDateTimeRangePreset(),
                      subject: ServiceAnalysisSubject(service),
                    ).push(context),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      sliverPersistentHeaderDelegate: ChipTabBarPersistentHeaderDelegate(
        filtersWidget: TabAwareSortButton(onPressed: _showArrangementSheet),
        tabs: [
          (
            label: texts.meetingTabs.classes,
            icon: viewableObjectService.getDefaultIconFor<Class>(),
          ),
          (
            label: texts.meetingTabs.groups,
            icon: viewableObjectService.getDefaultIconFor<Group>(),
          ),
          (
            label: texts.meetingTabs.persons,
            icon: viewableObjectService.getDefaultIconFor<Person>(),
          ),
        ],
        viewableObjectService: ref.read(viewableObjectServiceProvider),
      ),
      tabsContentBuilders: {
        Class: (_) => StreamBuilder(
          stream: classesArrangement.stream,
          initialData: classesArrangement.value,
          builder: (context, arrangementSnapshot) => ViewableObjectList(
            itemBuilder: (_, class_, config) => ViewableObjectCard<Class>(
              class_,
              config:
                  config?.copyWith(
                    secondLineField:
                        arrangementSnapshot.data?.effectiveSecondLineField,
                  ) ??
                  ViewableObjectWidgetConfig(
                    secondLineField:
                        arrangementSnapshot.data?.effectiveSecondLineField,
                  ),
            ),
            type: ViewableObjectListType.grid3,
            scrollController: PrimaryScrollController.maybeOf(context),
            nestedScrollOverlapHandle:
                NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            objectsController: _classesController,
          ),
        ),
        Group: (_) => OrderedViewableObjectList(
          arrangementController: groupsArrangement,
          objectsController: _groupsController,
        ),
        Person: (_) => OrderedViewableObjectList(
          arrangementController: personsArrangement,
          objectsController: _personsController,
        ),
      },
      notFoundBuilder: (context) => Center(
        child: Text(
          texts.viewService.notFound,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      editButtonBuilder: (context, service) => IconButton(
        tooltip: texts.meetingDetails.editTooltip,
        onPressed: () => EditServiceRoute(
          intent: UpdateService(service: service),
        ).push(context),
        icon: const Icon(Symbols.edit),
      ),
      bottomNavBarBuilder: (_, tabController) => TabbedTotalCountLabel(
        tabController: tabController,
        unitByController: {
          _classesController: texts.meetingUnits.schoolClass,
          _groupsController: texts.meetingUnits.group,
          _personsController: texts.meetingUnits.person,
        },
      ),
      floatingActionButtonBuilder: (context, tabController, service) =>
          SwitchingFAB.fromTabController(
            tabController: tabController,
            icons: const [
              Icon(Symbols.group_add),
              Icon(Symbols.group_add),
              Icon(Symbols.person_add),
            ],
            onTap: (newIndex) {
              if (newIndex == 0) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap(
                    service,
                    AnalyticsEntityType.class$,
                    relation: EntityRelation.child,
                  ),
                );
                unawaited(
                  EditClassRoute(
                    intent: CreateClassInService(service: service),
                  ).push(context),
                );
              } else if (newIndex == 1) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap(
                    service,
                    AnalyticsEntityType.group,
                    relation: EntityRelation.child,
                  ),
                );
                unawaited(
                  EditGroupRoute(
                    intent: CreateGroupInService(service: service),
                  ).push(context),
                );
              } else if (newIndex == 2) {
                AnalyticsService.I.track(
                  EntityRelatedCreateTap(
                    service,
                    AnalyticsEntityType.person,
                    relation: EntityRelation.member,
                  ),
                );
                unawaited(
                  EditPersonRoute(
                    intent: CreatePersonInService(service: service),
                  ).push(context),
                );
              }
            },
          ),
    );
  }

  int getNewIndex(double offset, int currentIndex) {
    return offset.isNegative
        ? (currentIndex + offset).floor()
        : (currentIndex + offset).ceil();
  }

  Future<void> _showArrangementSheet(int currentTabIndex) async {
    final arrangementController = [
      _classesArrangement,
      _groupsArrangement,
      _personsArrangement,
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
    _classesArrangement.dispose();
    _groupsArrangement.dispose();
    _personsArrangement.dispose();

    super.dispose();
  }
}

abstract final class ViewServiceKeys extends WidgetKeys {
  static const Key openRosterButton = ValueKey((
    ViewServiceKeys,
    #openRosterButton,
  ));
}
