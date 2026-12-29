import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/presentation/utils/class_attendance_rate_name.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_kpi_grid.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_kpi_tile.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class SingleDayKpisSummaryGrid extends StatelessWidget {
  final SingleDayMeetingsAttendanceAnalysis analysis;

  const SingleDayKpisSummaryGrid({required this.analysis, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).dataAnalysis;
    final topClass = analysis.topClass;
    final lowestClass = analysis.lowestClass;

    return AttendanceKpiGrid(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        AttendanceKpiTile(
          icon: const Icon(Symbols.percent),
          label: texts.singleDayKpis.rate,
          value: analysis.overallAttendanceRateLabel,
          emphasized: true,
        ),
        AttendanceKpiTile(
          key: SingleDayKpisSummaryGridKeys.attendedTile,
          icon: const Icon(Symbols.groups),
          label: texts.singleDayKpis.total,
          value: analysis.attendedPersonsCount.toString(),
          caption: texts.singleDayKpis.outOf(count: analysis.rosterSize),
        ),
        if (analysis.hasClassRanking) ...[
          AttendanceKpiTile(
            icon: const Icon(Symbols.workspace_premium),
            label: texts.singleDayKpis.topClass,
            value: topClass?.displayNameIn(Translations.of(context)) ?? '—',
            caption: topClass?.ratePercentLabel,
          ),
          AttendanceKpiTile(
            icon: const Icon(Symbols.trending_down),
            label: texts.singleDayKpis.lowestClass,
            value: lowestClass?.displayNameIn(Translations.of(context)) ?? '—',
            caption: lowestClass?.ratePercentLabel,
          ),
        ],
      ],
    );
  }
}

abstract final class SingleDayKpisSummaryGridKeys extends WidgetKeys {
  static const Key attendedTile = ValueKey((
    SingleDayKpisSummaryGridKeys,
    #attendedTile,
  ));
}
