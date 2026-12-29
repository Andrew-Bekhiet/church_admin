import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/data/models/meeting_day.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_granularity.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_kpi_grid.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_kpi_tile.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingKpisSummaryGrid extends StatelessWidget {
  final int heldCount;
  final double averageAttendance;
  final MeetingDay? peak;
  final AttendanceGranularity granularity;
  final DateTime? latestDay;

  const MeetingKpisSummaryGrid({
    required this.heldCount,
    required this.averageAttendance,
    required this.peak,
    required this.granularity,
    required this.latestDay,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).dataAnalysis;
    final latest = latestDay;
    final peak = this.peak;

    return AttendanceKpiGrid(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        AttendanceKpiTile(
          icon: const Icon(Symbols.groups),
          label: texts.meetingKpis.average,
          value: averageAttendance.toStringAsFixed(1),
          emphasized: true,
        ),
        AttendanceKpiTile(
          icon: const Icon(Symbols.trending_up),
          label: texts.meetingKpis.bestAttendance(
            granularity: texts.granularity(granularity: granularity),
          ),
          value: peak?.totalCount.toString() ?? '—',
          caption: switch (granularity) {
            _ when peak == null => null,
            AttendanceGranularity.month => DateFormat.yMMM(
              'ar',
            ).format(peak.day),
            AttendanceGranularity.week ||
            AttendanceGranularity.day => DateFormat.yMMMd(
              'ar',
            ).format(peak.day),
          },
        ),
        AttendanceKpiTile(
          icon: const Icon(Symbols.event_available),
          label: texts.meetingKpis.heldCount,
          value: heldCount.toString(),
        ),
        AttendanceKpiTile(
          icon: const Icon(Symbols.event),
          label: texts.meetingKpis.latest,
          value: latest == null ? '—' : DateFormat.yMMMd('ar').format(latest),
        ),
      ],
    );
  }
}
