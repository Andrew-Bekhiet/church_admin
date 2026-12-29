import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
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
import 'package:church_admin/src/features/entity_kit/presentation/list_arrangement_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/view_object_details.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/chip_tab_bar_persistent_header_delegate.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/ordered_viewable_object_list.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/total_count_label.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_card.dart';
import 'package:church_admin/src/features/history/domain/models/history_kind.dart';
import 'package:church_admin/src/features/history/domain/models/history_tracking.dart';
import 'package:church_admin/src/features/history/presentation/widgets/history_property.dart';
import 'package:church_admin/src/features/meetings/domain/group_edit/group_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/presentation/utils/open_roster_label.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/relationships/persons_groups.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_users.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ViewGroup extends ConsumerStatefulWidget {
  final Group? group;
  final String groupId;

  const ViewGroup({
    required this.groupId,
    this.group,
    super.key,
  });

  @override
  ConsumerState<ViewGroup> createState() => _ViewGroupState();
}

class _ViewGroupState extends ConsumerState<ViewGroup> {
  late final _databaseService = ref.read(databaseServiceProvider);
  late final _personsController = ViewableObjectListController(
    objectsPaginatableStream: _databaseService.persons.streamAll(
      where: Stream.value(
        [
          Filter(
            PersonFields().groupsRel.redirectTo(PersonsGroupsFields().groupId),
            PrimitiveOperator.eq,
            widget.groupId,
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
    inServiceContext: true,
    defaultOrderBy: () => [
      OrderBy(field: PersonFields().studyYear),
      OrderBy(field: PersonFields().name),
    ],
  );
  late final viewableObjectService = ref.read(viewableObjectServiceProvider);

  late final stream = ref
      .read(databaseServiceProvider)
      .groups
      .streamSingleById(
        id: widget.groupId,
      );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings;
    final databaseService = _databaseService;
    final personsArrangement = _personsArrangement;

    return ViewObjectDetails(
      object: widget.group,
      objectId: widget.groupId,
      objectStream: stream,
      sliverPersistentHeaderDelegate: ChipTabBarPersistentHeaderDelegate(
        filtersWidget: IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          icon: const Icon(Symbols.sort),
          onPressed: _showArrangementSheet,
        ),
        tabs: [
          (
            icon: viewableObjectService.getDefaultIconFor<Person>(),
            label: texts.meetingTabs.persons,
          ),
        ],
        viewableObjectService: ref.read(viewableObjectServiceProvider),
      ),
      tabsContentBuilders: {
        Group: (_) => OrderedViewableObjectList(
          arrangementController: personsArrangement,
          objectsController: _personsController,
        ),
      },
      detailsBuilder: (context, group) => SliverList(
        delegate: SliverChildListDelegate(
          [
            ListTile(
              title: Text(texts.groupFields.service),
              subtitle: switch (group.service) {
                final service? => Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ViewableObjectCard(service),
                ),
                null => Text(texts.viewGroup.none),
              },
            ),
            ListTile(
              title: Text(texts.viewGroup.validity),
              subtitle: switch (group.validity) {
                final validity? => Text(
                  texts.viewGroup.validityRange(
                    start: DateFormat('yyyy/M/d').format(validity.start),
                    end: DateFormat('yyyy/M/d').format(validity.end),
                  ),
                ),
                null => Text(texts.viewGroup.none),
              },
            ),
            if ([
                  ?group.defaultMeeting,
                  ...?group.meetings,
                ].firstWhereOrNull((m) => !m.isArchived)
                case final defaultMeeting?)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FilledButton.icon(
                  key: ViewGroupKeys.openRosterButton,
                  style: Theme.of(context).largeFilledButtonStyle,
                  icon: const Icon(Symbols.productivity),
                  label: Text(
                    AttendanceRecordRights.resolve(
                      user: ref.read(authBlocProvider).currentUserData,
                      meeting: defaultMeeting,
                    ).openRosterLabelIn(Translations.of(context)),
                  ),
                  onPressed: () {
                    AnalyticsService.I.track(EntityAttendanceRecordOpen(group));
                    unawaited(
                      RecordAttendanceRoute(
                        meeting: defaultMeeting,
                      ).push(context),
                    );
                  },
                ),
              ),
            ListTile(
              title: FilledButton.icon(
                icon: const Icon(Symbols.query_stats),
                label: Text(texts.viewGroup.statistics),
                onPressed: () {
                  AnalyticsService.I.track(EntityStatisticsOpen(group));
                  unawaited(
                    MeetingsAnalysisRoute(
                      title: texts.meetingDetails.statisticsTitle(
                        name: group.name,
                      ),
                      initialRangePreset: PastQuarterDateTimeRangePreset(),
                      subject: GroupAnalysisSubject(group),
                    ).push(context),
                  );
                },
              ),
            ),
            HistoryProperty(
              name: texts.meetingDetails.lastDataUpdate,
              trackedAs: TrackedHistory(HistoryKind.edit, group),
              value: group.lastEdit?.time,
              getHistoryListController: () => ViewableObjectListController(
                objectsPaginatableStream: databaseService.history
                    .paginateEditHistory<Group>(id: group.id),
              ),
            ),
            ListTile(
              title: Text(texts.viewGroup.adminUsers),
              subtitle: switch (group.adminUsers) {
                final adminUsers? when adminUsers.isNotEmpty => AdminUsers(
                  users: adminUsers,
                ),
                _ => Text(texts.viewGroup.noAdminUsers),
              },
            ),
          ],
        ),
      ),
      notFoundBuilder: (context) => Center(
        child: Text(
          texts.viewGroup.notFound,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      editButtonBuilder: (context, group) => IconButton(
        tooltip: texts.meetingDetails.editTooltip,
        onPressed: () => EditGroupRoute(
          intent: UpdateGroup(group: group),
        ).push(context),
        icon: const Icon(Symbols.edit),
      ),
      bottomNavBarBuilder: (_, _) => TotalCountLabel(
        countStream: _personsController.totalCountStream.map(
          (count) => count == null
              ? null
              : texts.meetingDetails.personsCount(count: count),
        ),
      ),
      floatingActionButtonBuilder: (context, _, group) => FloatingActionButton(
        onPressed: () {
          AnalyticsService.I.track(
            EntityRelatedCreateTap(
              group,
              AnalyticsEntityType.person,
              relation: EntityRelation.member,
            ),
          );
          unawaited(
            EditPersonRoute(
              intent: CreatePersonInGroup(group: group),
            ).push(context),
          );
        },
        child: const Icon(Symbols.person_add),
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

abstract final class ViewGroupKeys extends WidgetKeys {
  static const Key openRosterButton = ValueKey((
    ViewGroupKeys,
    #openRosterButton,
  ));
}
