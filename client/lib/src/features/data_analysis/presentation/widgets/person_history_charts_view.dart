import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/data_analysis/data/models/history_aggregate_data.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_analysis_options.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/person_analysis_chart.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/entity_kit/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:material_ui/material_ui.dart';

typedef HistoryChartSpec = ({
  bool Function(PersonAnalysisOptions) enabled,
  HistoryAggregateData? Function(Person?) aggregate,
  ViewableObjectListController<LastRecordedByInfo> Function(String personId)
  controller,
  String title,
  String lastTimeName,
});

class PersonHistoryChartsView extends StatefulWidget {
  static final List<HistoryChartSpec> _historyChartSpecs = [
    (
      enabled: (o) => o.kodasAnalysis,
      aggregate: (p) => p?.kodasHistoryAggregate,
      controller: (personId) => ViewableObjectListController(
        objectsPaginatableStream: DatabaseService.I.history
            .paginatePersonKodasHistory(personId: personId),
      ),
      title: 'حضور القداس',
      lastTimeName: 'أخر حضور قداس',
    ),
    (
      enabled: (o) => o.confessionAnalysis,
      aggregate: (p) => p?.confessionHistoryAggregate,
      controller: (personId) => ViewableObjectListController(
        objectsPaginatableStream: DatabaseService.I.history
            .paginatePersonConfessionHistory(personId: personId),
      ),
      title: 'الاعتراف',
      lastTimeName: 'أخر اعتراف',
    ),
    (
      enabled: (o) => o.callHistoryAnalysis,
      aggregate: (p) => p?.callHistoryAggregate,
      controller: (personId) => ViewableObjectListController(
        objectsPaginatableStream: DatabaseService.I.history
            .paginatePersonCallHistory(personId: personId),
      ),
      title: 'خدمة المكالمات',
      lastTimeName: 'أخر مكالمة',
    ),
    (
      enabled: (o) => o.visitHistoryAnalysis,
      aggregate: (p) => p?.visitHistoryAggregate,
      controller: (personId) => ViewableObjectListController(
        objectsPaginatableStream: DatabaseService.I.history
            .paginatePersonVisitHistory(personId: personId),
      ),
      title: 'الافتقاد',
      lastTimeName: 'أخر افتقاد',
    ),
    (
      enabled: (o) => o.editHistoryAnalysis,
      aggregate: (p) => p?.editHistoryAggregate,
      controller: (personId) => ViewableObjectListController(
        objectsPaginatableStream: DatabaseService.I.history
            .paginateEditHistory<Person>(id: personId),
      ),
      title: 'تحديث البيانات',
      lastTimeName: 'أخر تحديث للبيانات',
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
  State<PersonHistoryChartsView> createState() =>
      _PersonHistoryChartsViewState();
}

class _PersonHistoryChartsViewState extends State<PersonHistoryChartsView> {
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
                      getHistoryListController: () =>
                          spec.controller(person.id),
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

  Future<Person?> _loadAnalysis() =>
      DatabaseService.I.persons.getPersonAnalysis(
        personId: widget.person.id,
        options: widget.options,
      );
}
