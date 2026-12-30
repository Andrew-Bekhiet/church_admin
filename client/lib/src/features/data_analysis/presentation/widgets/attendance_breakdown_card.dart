import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_breakdown.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_breakdown_slice.dart';
import 'package:church_admin/src/features/data_analysis/presentation/servant_row_colors.dart';
import 'package:church_admin/src/features/data_analysis/presentation/utils/attendance_counts_label.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_breakdown_pie.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/attendance_breakdown_row_tile.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tinycolor2/tinycolor2.dart';

/// Shows the total under the pie while closed, and as the last line of the list
/// while open.
class AttendanceBreakdownCard extends StatefulWidget {
  static const int _hueCircleDegrees = 360;

  final AttendanceBreakdown breakdown;

  const AttendanceBreakdownCard({required this.breakdown, super.key});

  @override
  State<AttendanceBreakdownCard> createState() =>
      _AttendanceBreakdownCardState();
}

class _AttendanceBreakdownCardState extends State<AttendanceBreakdownCard> {
  final ExpansibleController _expansion = ExpansibleController();

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final breakdown = widget.breakdown;

    return Material(
      color: colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Expansible(
        controller: _expansion,
        headerBuilder: (_, animation) => MergeSemantics(
          child: Semantics(
            button: true,
            expanded: _expansion.isExpanded,
            child: InkWell(
              key: AttendanceBreakdownCardKeys.header,
              onTap: _toggleExpansion,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            texts.attendance.audience(
                              audience: breakdown.audience,
                            ),
                            style: textTheme.titleMedium,
                          ),
                        ),
                        RotationTransition(
                          turns: animation.drive(Tween(begin: 0, end: 0.5)),
                          child: const Icon(Symbols.expand_more),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AttendanceBreakdownPie(
                          slices: [
                            for (final (index, row) in breakdown.rows.indexed)
                              AttendanceBreakdownSlice(
                                counts: row.counts,
                                color: _colorOfRowAt(index),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (!animation.isCompleted)
                      SizeTransition(
                        sizeFactor: ReverseAnimation(animation),
                        child: FadeTransition(
                          opacity: ReverseAnimation(animation),
                          child: SizedBox(
                            key: AttendanceBreakdownCardKeys.totalUnderPie,
                            width: double.infinity,
                            child: Column(
                              children: [
                                Text(
                                  breakdown.counts.rateLabel,
                                  style: textTheme.headlineSmall,
                                ),
                                Text(
                                  breakdown.counts.labelIn(texts),
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        bodyBuilder: (_, animation) => FadeTransition(
          opacity: animation,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              children: [
                for (final (index, row) in breakdown.rows.indexed)
                  AttendanceBreakdownRowTile(
                    key: AttendanceBreakdownCardKeys.rowFor(index),
                    row: row,
                    color: _colorOfRowAt(index),
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Divider(),
                ),
                Padding(
                  key: AttendanceBreakdownCardKeys.totalLine,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: MergeSemantics(
                    child: DefaultTextStyle.merge(
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      child: Row(
                        spacing: 16,
                        children: [
                          Expanded(
                            child: Text(texts.dataAnalysis.breakdown.total),
                          ),
                          Text(breakdown.counts.rateLabel),
                          Text(breakdown.counts.labelIn(texts)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _colorOfRowAt(int index) {
    final colorScheme = ColorScheme.of(context);
    final AttendanceBreakdown(:audience, :rows) = widget.breakdown;

    return switch (audience) {
      AttendanceRosterAudienceView.persons => switch (rows[index].color) {
        null || Colors.transparent => colorScheme.primary.spin(
          index * AttendanceBreakdownCard._hueCircleDegrees / rows.length,
        ),
        final color => color,
      },
      AttendanceRosterAudienceView.servants =>
        ServantRowColors.of(context).elementAtOrNull(index) ??
            colorScheme.outline,
    };
  }

  void _toggleExpansion() {
    _expansion.isExpanded ? _expansion.collapse() : _expansion.expand();
    AnalyticsService.I.track(
      AnalysisBreakdownToggle(
        widget.breakdown.audience,
        isExpanded: _expansion.isExpanded,
      ),
    );
  }

  @override
  void dispose() {
    _expansion.dispose();
    super.dispose();
  }
}

abstract final class AttendanceBreakdownCardKeys extends WidgetKeys {
  static const Key header = ValueKey((AttendanceBreakdownCardKeys, #header));
  static const Key totalUnderPie = ValueKey((
    AttendanceBreakdownCardKeys,
    #totalUnderPie,
  ));
  static const Key totalLine = ValueKey((
    AttendanceBreakdownCardKeys,
    #totalLine,
  ));
  static Key rowFor(int index) =>
      ValueKey((AttendanceBreakdownCardKeys, #rowFor, index));
}
