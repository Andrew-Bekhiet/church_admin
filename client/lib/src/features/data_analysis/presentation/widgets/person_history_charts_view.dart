import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/history_dao.dart';
import 'package:church_admin/src/features/data_analysis/data/models/history_aggregate_data.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_analysis_options.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/person_analysis_chart.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef HistoryChartSpec = ({
  bool Function(PersonAnalysisOptions) enabled,
  HistoryAggregateData? Function(Person?) aggregate,
  ViewableObjectListController<LastRecordedByInfo> Function(
    HistoryDAO history,
    String personId,
  )
  controller,
  String title,
  String lastTimeName,
});

class PersonHistoryChartsView extends ConsumerStatefulWidget {
  static final List<HistoryChartSpec> _historyChartSpecs = [
    (
      enabled: (o) => o.kodasAnalysis,
      aggregate: (p) => p?.kodasHistoryAggregate,
      controller: (history, personId) => ViewableObjectListController(
        objectsPaginatableStream: history.paginatePersonKodasHistory(
          personId: personId,
        ),
      ),
      title: t.dataAnalysis.section(section: .kodas),
      lastTimeName: t.dataAnalysis.lastTime.kodas,
    ),
    (
      enabled: (o) => o.confessionAnalysis,
      aggregate: (p) => p?.confessionHistoryAggregate,
      controller: (history, personId) => ViewableObjectListController(
        objectsPaginatableStream: history.paginatePersonConfessionHistory(
          personId: personId,
        ),
      ),
      title: t.dataAnalysis.section(section: .confession),
      lastTimeName: t.dataAnalysis.lastTime.confession,
    ),
    (
      enabled: (o) => o.callHistoryAnalysis,
      aggregate: (p) => p?.callHistoryAggregate,
      controller: (history, personId) => ViewableObjectListController(
        objectsPaginatableStream: history.paginatePersonCallHistory(
          personId: personId,
        ),
      ),
      title: t.dataAnalysis.section(section: .calls),
      lastTimeName: t.dataAnalysis.lastTime.calls,
    ),
    (
      enabled: (o) => o.visitHistoryAnalysis,
      aggregate: (p) => p?.visitHistoryAggregate,
      controller: (history, personId) => ViewableObjectListController(
        objectsPaginatableStream: history.paginatePersonVisitHistory(
          personId: personId,
        ),
      ),
      title: t.dataAnalysis.section(section: .visits),
      lastTimeName: t.dataAnalysis.lastTime.visits,
    ),
    (
      enabled: (o) => o.editHistoryAnalysis,
      aggregate: (p) => p?.editHistoryAggregate,
      controller: (history, personId) => ViewableObjectListController(
        objectsPaginatableStream: history.paginateEditHistory<Person>(
          id: personId,
        ),
      ),
      title: t.dataAnalysis.section(section: .edits),
      lastTimeName: t.dataAnalysis.lastTime.edits,
    ),
  ];

  final Person person;
  final PersonAnalysisOptions options;

  DateTimeRange get dateRange => options.dateRange;

  const PersonHistoryChartsView({
    required this.person,
    required this.options,
    super.key,
  });

  @override
  ConsumerState<PersonHistoryChartsView> createState() =>
      _PersonHistoryChartsViewState();
}

class _PersonHistoryChartsViewState
    extends ConsumerState<PersonHistoryChartsView> {
  late Future<Person?> _analysis = _loadAnalysis();

  @override
  void didUpdateWidget(PersonHistoryChartsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.person.id != widget.person.id ||
        oldWidget.options != widget.options) {
      _analysis = _loadAnalysis();
    }
  }

  @override
  Widget build(BuildContext context) {
    final databaseService = ref.read(databaseServiceProvider);
    final person = widget.person;
    final options = widget.options;

    return FutureBuilder<Person?>(
      initialData: person,
      future: _analysis,
      builder: (_, snapshot) {
        if (snapshot.error case final error?) {
          return ErrorWidget.builder(
            FlutterErrorDetails(exception: error),
          );
        }

        final loaded = snapshot.data;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final spec in PersonHistoryChartsView._historyChartSpecs)
              if (spec.enabled(options))
                switch (spec.aggregate(loaded)) {
                  null => const Center(child: CircularProgressIndicator()),
                  final aggregate => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: PersonAnalysisChart(
                      analysisData: aggregate,
                      getHistoryListController: () => spec.controller(
                        databaseService.history,
                        person.id,
                      ),
                      title: spec.title,
                      range: widget.dateRange,
                      lastTimeName: spec.lastTimeName,
                    ),
                  ),
                },
          ],
        );
      },
    );
  }

  Future<Person?> _loadAnalysis() => ref
      .read(databaseServiceProvider)
      .persons
      .getPersonAnalysis(
        personId: widget.person.id,
        options: widget.options,
      );
}
