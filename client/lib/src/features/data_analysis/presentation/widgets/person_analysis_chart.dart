import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/data/models/history_aggregate_data.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_trend_chart.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/history/presentation/widgets/history_property.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class PersonAnalysisChart extends StatelessWidget {
  final DateTimeRange range;
  final HistoryAggregateData analysisData;
  final ViewableObjectListController<LastRecordedByInfo> Function()
  getHistoryListController;

  final String title;
  final String lastTimeName;
  final Color? color;
  final bool showTime;

  const PersonAnalysisChart({
    required this.title,
    required this.lastTimeName,
    required this.range,
    required this.analysisData,
    required this.getHistoryListController,
    this.showTime = true,
    this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).dataAnalysis;
    final themeData = Theme.of(context);
    if (analysisData.aggregate.count == 0) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Text(
            title,
            style: themeData.textTheme.headlineSmall,
          ),
          const SizedBox(height: 10),
          Text(
            texts.analysisChart.noRecords,
            style: themeData.textTheme.titleMedium,
          ),
        ],
      );
    }

    final colorScheme = themeData.colorScheme;
    final groupedByDay = analysisData.nodes.groupListsBy(
      (n) => DateTime(n.time.year, n.time.month, n.time.day),
    );
    final points = groupedByDay.entries
        .map((e) => (e.key, e.value.length))
        .toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 10),
        Text(
          title,
          style: themeData.textTheme.headlineSmall,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: AttendanceTrendChart(
            points: points,
            color: color ?? colorScheme.secondary,
          ),
        ),
        ListTile(
          title: Text(texts.analysisChart.total),
          trailing: Text(
            analysisData.aggregate.count.toString(),
            style: themeData.textTheme.bodyMedium,
          ),
        ),
        HistoryProperty(
          name: lastTimeName,
          value: analysisData.aggregate.max?.time,
          getHistoryListController: getHistoryListController,
          showTime: showTime,
        ),
      ],
    );
  }
}
