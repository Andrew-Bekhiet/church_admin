import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tinycolor2/tinycolor2.dart';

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

    if (analysis.rosterSize == 0 && analysis.meetings.isEmpty) {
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
              colors: _rowColorsOf(breakdown, context),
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
              'تفاصيل حسب الاجتماعات',
              style: textTheme.titleLarge,
            ),
          ),
          for (final summary in analysis.meetings)
            ListTile(
              leading: MeetingAvatar(meeting: summary.meeting, radius: 18),
              title: Text(summary.meeting.name),
              trailing: Text(
                summary.totalAttendances.toString(),
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ],
    );
  }

  List<Color> _rowColorsOf(
    AttendanceBreakdown breakdown,
    BuildContext context,
  ) {
    final colorScheme = ColorScheme.of(context);
    final rows = breakdown.rows;

    return switch (breakdown.audience) {
      AttendanceRosterAudienceView.persons => [
        for (final (index, row) in rows.indexed)
          switch (row.color) {
            null || Colors.transparent => colorScheme.primary.spin(
              index * 360 / rows.length,
            ),
            final color => color,
          },
      ],
      AttendanceRosterAudienceView.servants => [
        for (final index in Iterable<int>.generate(rows.length))
          ServedStudyYearColors.of(context).colors.elementAtOrNull(index) ??
              colorScheme.outline,
      ],
    };
  }
}

abstract final class SingleDayAttendanceViewKeys extends WidgetKeys {
  static Key breakdownFor(AttendanceRosterAudienceView audience) =>
      ValueKey((SingleDayAttendanceViewKeys, #breakdownFor, audience));
}
