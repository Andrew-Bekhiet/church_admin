import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_color_stripe.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_breakdown_card.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/empty_attendance_message.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/single_day_kpis_summary_grid.dart';
import 'package:material_ui/material_ui.dart';

/// Single-day KPIs are roster-derived, so a day with a roster but zero
/// recorded attendance still shows its 0% KPIs and class breakdown; the empty
/// state only appears when there is genuinely nothing to show.
class SingleDayAttendanceView extends StatelessWidget {
  final SingleDayMeetingsAttendanceAnalysis analysis;

  const SingleDayAttendanceView({required this.analysis, super.key});

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final textTheme = themeData.textTheme;

    if (analysis.counts.expected == 0 && analysis.meetings.isEmpty) {
      return const EmptyAttendanceMessage();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        SingleDayKpisSummaryGrid(analysis: analysis),
        for (final breakdown in analysis.breakdowns)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AttendanceBreakdownCard(
              key: SingleDayAttendanceViewKeys.breakdownFor(breakdown.audience),
              breakdown: breakdown,
            ),
          ),
        if (analysis.hasMeetingBreakdown) ...[
          Divider(
            height: 32,
            thickness: 1.5,
            color: themeData.colorScheme.outline.withValues(alpha: 0.4),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              Translations.of(context)
                  .dataAnalysis
                  .singleDayView
                  .breakdownTitle,
              style: textTheme.titleLarge,
            ),
          ),
          for (final summary in analysis.meetings)
            MeetingColorStripe(
              key: MeetingColorStripeKeys.selfFor(summary.meeting.id),
              color: summary.meeting.color,
              child: ListTile(
                title: Text(summary.meeting.name),
                trailing: Text(
                  summary.totalAttendances.toString(),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

abstract final class SingleDayAttendanceViewKeys extends WidgetKeys {
  static Key breakdownFor(AttendanceRosterAudienceView audience) =>
      ValueKey((SingleDayAttendanceViewKeys, #breakdownFor, audience));
}
