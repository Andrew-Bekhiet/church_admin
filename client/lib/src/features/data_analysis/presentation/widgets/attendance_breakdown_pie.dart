import 'dart:math' as math;

import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

/// Each slice is as wide as the number who attended, and labelled with the
/// rate of its own row where the label fits.
class AttendanceBreakdownPie extends StatelessWidget {
  static const double _holeRadius = 26;
  static const double _ringThickness = 80;
  static const double _labelMargin = 10;
  static const double _darkestColorForDarkLabel = 0.18;

  final List<AttendanceBreakdownRow> rows;

  /// One colour for each of [rows].
  final List<Color> colors;

  const AttendanceBreakdownPie({
    required this.rows,
    required this.colors,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextTheme.of(
      context,
    ).titleSmall?.copyWith(fontWeight: FontWeight.bold);
    final textScaler = MediaQuery.textScalerOf(context);
    final attendedCount = rows.map((row) => row.counts.attended).sum;

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: (_holeRadius + _ringThickness) * 2,
        child: PieChart(
          PieChartData(
            sectionsSpace: 2,
            centerSpaceRadius: _holeRadius,
            startDegreeOffset: -90,
            pieTouchData: PieTouchData(enabled: false),
            sections: [
              if (attendedCount == 0)
                PieChartSectionData(
                  value: 1,
                  color: ColorScheme.of(context).outlineVariant,
                  radius: _ringThickness,
                  showTitle: false,
                ),
              for (final (index, row) in rows.indexed)
                if (row.counts.attended > 0)
                  PieChartSectionData(
                    value: row.counts.attended.toDouble(),
                    color: colors[index],
                    radius: _ringThickness,
                    cornerRadius: 3,
                    title: row.counts.rateLabel,
                    showTitle:
                        rows.length > 1 &&
                        _fitsInSlice(
                          row.counts.rateLabel,
                          style: labelStyle,
                          textScaler: textScaler,
                          shareOfPie: row.counts.attended / attendedCount,
                        ),
                    titleStyle: labelStyle?.copyWith(
                      color:
                          colors[index].computeLuminance() >
                              _darkestColorForDarkLabel
                          ? Colors.black87
                          : Colors.white,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  bool _fitsInSlice(
    String label, {
    required TextStyle? style,
    required TextScaler textScaler,
    required double shareOfPie,
  }) {
    final neededWidth =
        TextPainter.computeWidth(
          text: TextSpan(text: label, style: style),
          textDirection: TextDirection.ltr,
          textScaler: textScaler,
        ) +
        _labelMargin;
    const midRingRadius = _holeRadius + _ringThickness / 2;

    return neededWidth <= _ringThickness &&
        neededWidth <= 2 * math.pi * midRingRadius * shareOfPie;
  }
}
