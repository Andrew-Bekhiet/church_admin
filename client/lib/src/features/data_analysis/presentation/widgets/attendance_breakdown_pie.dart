import 'dart:math' as math;

import 'package:church_admin/src/core/widgets/session_replay_mask.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/attendance_breakdown_slice.dart';
import 'package:collection/collection.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

/// Each slice is as wide as the number who attended, and labelled with its own
/// rate where the label fits.
class AttendanceBreakdownPie extends StatelessWidget {
  static const double _holeRadius = 26;
  static const double _ringThickness = 80;
  static const double _outerRadius = _holeRadius + _ringThickness;
  static const double _midRingCircumference =
      math.pi * (_holeRadius + _outerRadius);
  static const double _labelMargin = 10;
  static const double _minLuminanceForDarkLabel = 0.18;

  final List<AttendanceBreakdownSlice> slices;

  const AttendanceBreakdownPie({required this.slices, super.key});

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextTheme.of(
      context,
    ).titleSmall?.copyWith(fontWeight: FontWeight.bold);
    final textScaler = MediaQuery.textScalerOf(context);
    final attendedCount = slices.map((slice) => slice.counts.attended).sum;

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: _outerRadius * 2,
        child: SessionReplayMask(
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
                for (final AttendanceBreakdownSlice(:counts, :color) in slices)
                  if (counts.attended > 0)
                    PieChartSectionData(
                      value: counts.attended.toDouble(),
                      color: color,
                      radius: _ringThickness,
                      cornerRadius: 3,
                      title: counts.rateLabel,
                      showTitle:
                          slices.length > 1 &&
                          _fitsInSlice(
                            counts.rateLabel,
                            style: labelStyle,
                            textScaler: textScaler,
                            shareOfPie: counts.attended / attendedCount,
                          ),
                      titleStyle: labelStyle?.copyWith(
                        color:
                            color.computeLuminance() > _minLuminanceForDarkLabel
                            ? Colors.black87
                            : Colors.white,
                      ),
                    ),
              ],
            ),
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

    return neededWidth <= _ringThickness &&
        neededWidth <= _midRingCircumference * shareOfPie;
  }
}
