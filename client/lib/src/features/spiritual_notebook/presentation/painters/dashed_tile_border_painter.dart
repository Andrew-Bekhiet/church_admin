import 'dart:math';

import 'package:material_ui/material_ui.dart';

class DashedTileBorderPainter extends CustomPainter {
  static const double _dashLength = 5;
  static const double _gapLength = 4;
  static const double _strokeWidth = 1.5;

  final Color color;
  final double radius;

  const DashedTileBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..strokeWidth = _strokeWidth
      ..style = PaintingStyle.stroke;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(_strokeWidth / 2),
          Radius.circular(radius),
        ),
      );
    for (final metric in outline.computeMetrics()) {
      for (
        double start = 0;
        start < metric.length;
        start += _dashLength + _gapLength
      ) {
        canvas.drawPath(
          metric.extractPath(start, min(start + _dashLength, metric.length)),
          pen,
        );
      }
    }
  }

  @override
  bool shouldRepaint(DashedTileBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
