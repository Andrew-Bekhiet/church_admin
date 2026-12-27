import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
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
  late final DatabaseService _databaseService;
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

  late final ListArrangementController _personsArrangement;
  late final viewableObjectService = ref.read(viewableObjectServiceProvider);

  late final stream = ref
      .read(databaseServiceProvider)
      .groups
      .streamSingleById(
        id: widget.groupId,
      );

  @override
  void initState() {
    super.initState();
    _databaseService = ref.read(databaseServiceProvider);
    _personsArrangement = ListArrangementController(
      preferences: ref.read(userPreferencesServiceProvider),
      type: AdvancedQueriesMetadata().person,
      inServiceContext: true,
      defaultOrderBy: () => [
        OrderBy(field: PersonFields().studyYear),
        OrderBy(field: PersonFields().name),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final databaseService = ref.read(databaseServiceProvider);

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
            label: 'المخدومين',
          ),
        ],
        viewableObjectService: ref.read(viewableObjectServiceProvider),
      ),
      tabsContentBuilders: {
        Group: (_) => OrderedViewableObjectList(
          arrangementController: _personsArrangement,
          objectsController: _personsController,
        ),
      },
      detailsBuilder: (context, group) => SliverList(
        delegate: SliverChildListDelegate(
          [
            ListTile(
              title: const Text('الخدمة'),
              subtitle: switch (group.service) {
                final service? => Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ViewableObjectCard(service),
                ),
                null => const Text('لا يوجد'),
              },
            ),
            ListTile(
              title: const Text('الصلاحية'),
              subtitle: switch (group.validity) {
                final validity? => Text(
                  'من ${DateFormat('yyyy/M/d').format(validity.start)} '
                  'إلى '
                  '${DateFormat('yyyy/M/d').format(validity.end)}',
                ),
                null => const Text('لا يوجد'),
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
                  style: Theme.of(context).largeFilledButtonStyle,
                  icon: const Icon(Symbols.productivity),
                  label: Text('تسجيل الحضور ل${defaultMeeting.name}'),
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
                label: const Text('احصائيات'),
                onPressed: () {
                  AnalyticsService.I.track(EntityStatisticsOpen(group));
                  unawaited(
                    MeetingsAnalysisRoute(
                      title: 'احصائيات ${group.name}',
                      initialRangePreset: PastQuarterDateTimeRangePreset(),
                      subject: GroupAnalysisSubject(group),
                    ).push(context),
                  );
                },
              ),
            ),
            HistoryProperty(
              name: 'أخر تحديث للبيانات',
              trackedAs: TrackedHistory(HistoryKind.edit, group),
              value: group.lastEdit?.time,
              getHistoryListController: () => ViewableObjectListController(
                objectsPaginatableStream: databaseService.history
                    .paginateEditHistory<Group>(id: group.id),
              ),
            ),
            ListTile(
              title: const Text('الخدام المسؤولين'),
              subtitle: switch (group.adminUsers) {
                final adminUsers? when adminUsers.isNotEmpty => AdminUsers(
                  users: adminUsers,
                ),
                _ => const Text('لا يوجد خدام محددين للفصل'),
              },
            ),
          ],
        ),
      ),
      notFoundBuilder: (context) => Center(
        child: Text(
          'لم يتم العثور على المجموعة',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      editButtonBuilder: (context, group) => IconButton(
        tooltip: 'تعديل',
        onPressed: () => EditGroupRoute(
          intent: UpdateGroup(group: group),
        ).push(context),
        icon: const Icon(Symbols.edit),
      ),
      bottomNavBarBuilder: (_, _) => TotalCountLabel(
        countStream: _personsController.totalCountStream.map(
          (c) => '$c مخدوم',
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
