import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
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
import 'package:church_admin/src/features/history/domain/models/history_kind.dart';
import 'package:church_admin/src/features/history/domain/models/history_tracking.dart';
import 'package:church_admin/src/features/history/presentation/widgets/history_property.dart';
import 'package:church_admin/src/features/meetings/domain/class_edit/class_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/relationships/classes_persons.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ViewClass extends ConsumerStatefulWidget {
  final Class? $class;
  final String classId;

  const ViewClass({required this.classId, this.$class, super.key});

  @override
  ConsumerState<ViewClass> createState() => _ViewClassState();
}

class _ViewClassState extends ConsumerState<ViewClass> {
  late final DatabaseService _databaseService;
  late final _personsController = ViewableObjectListController(
    objectsPaginatableStream: _databaseService.persons.streamAll(
      where: Stream.value([
        Filter(
          PersonFields().classesRel.redirectTo(ClassesPersonsFields().classId),
          PrimitiveOperator.eq,
          widget.classId,
        ),
      ]),
      orderBy: _personsArrangement.orderByStream,
      secondLineField: _personsArrangement.secondLineFieldStream,
    ),
  );

  late final ListArrangementController _personsArrangement;

  late final stream = ref
      .read(databaseServiceProvider)
      .classes
      .streamSingleById(
        id: widget.classId,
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
      objectId: widget.classId,
      object: widget.$class,
      objectStream: stream,
      tabsContentBuilders: {
        Person: (_) => OrderedViewableObjectList(
          arrangementController: _personsArrangement,
          objectsController: _personsController,
        ),
      },
      notFoundBuilder: (context) => Center(
        child: Text(
          'لم يتم العثور على الفصل',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      editButtonBuilder: (context, $class) => IconButton(
        tooltip: 'تعديل',
        onPressed: () => EditClassRoute(
          intent: UpdateClass(class$: $class),
        ).push(context),
        icon: const Icon(Symbols.edit),
      ),
      detailsBuilder: (context, $class) => SliverList(
        delegate: SliverChildListDelegate([
          HistoryProperty(
            name: 'أخر تحديث للبيانات',
            trackedAs: TrackedHistory(HistoryKind.edit, $class),
            value: $class.lastEdit?.time,
            getHistoryListController: () => ViewableObjectListController(
              objectsPaginatableStream: databaseService.history
                  .paginateEditHistory<Class>(
                    id: $class.id,
                  ),
            ),
          ),
          ListTile(
            title: FilledButton.icon(
              style: Theme.of(context).largeFilledButtonStyle,
              icon: const Icon(Symbols.query_stats),
              label: const Text('الاحصائيات'),
              onPressed: () {
                AnalyticsService.I.track(EntityStatisticsOpen($class));
                unawaited(
                  MeetingsAnalysisRoute(
                    title: 'احصائيات ${$class.name}',
                    initialRangePreset: PastQuarterDateTimeRangePreset(),
                    subject: ClassAnalysisSubject($class),
                  ).push(context),
                );
              },
            ),
          ),
        ]),
      ),
      sliverPersistentHeaderDelegate: ChipTabBarPersistentHeaderDelegate(
        filtersWidget: IconButton(
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          icon: const Icon(Symbols.sort),
          onPressed: _showArrangementSheet,
        ),
        tabs: [
          (
            icon: ref
                .read(viewableObjectServiceProvider)
                .getDefaultIconFor<Person>(),
            label: 'المخدومين',
          ),
        ],
        viewableObjectService: ref.read(viewableObjectServiceProvider),
      ),
      bottomNavBarBuilder: (_, _) => TotalCountLabel(
        countStream: _personsController.totalCountStream.map(
          (c) => '$c مخدوم',
        ),
      ),
      floatingActionButtonBuilder: (context, _, class$) => FloatingActionButton(
        key: ViewClassKeys.addPersonButton,
        onPressed: () {
          AnalyticsService.I.track(
            EntityRelatedCreateTap(
              class$,
              AnalyticsEntityType.person,
              relation: EntityRelation.member,
            ),
          );
          unawaited(
            EditPersonRoute(
              intent: CreatePersonInClass(class$: class$),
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

abstract final class ViewClassKeys extends WidgetKeys {
  static const Key addPersonButton = ValueKey((
    ViewClassKeys,
    #addPersonButton,
  ));
}
