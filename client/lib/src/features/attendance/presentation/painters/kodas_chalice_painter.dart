import 'package:material_ui/material_ui.dart';

class KodasChalicePainter extends CustomPainter {
  static const double _viewBox = 24;
  static const double _strokeWidth = 1.6;
  static const List<Offset> _crossUpright = [Offset(12, 1.6), Offset(12, 6.4)];
  static const List<Offset> _crossBeam = [Offset(9.6, 3.6), Offset(14.4, 3.6)];
  static const Offset _cupRimLeft = Offset(5, 8.8);
  static const Offset _cupRimRight = Offset(19, 8.8);
  static const Offset _cupRightBulge = Offset(19, 12.9);
  static const Offset _cupRightTaper = Offset(16, 15.4);
  static const Offset _cupBase = Offset(12, 15.4);
  static const Offset _cupLeftTaper = Offset(8, 15.4);
  static const Offset _cupLeftBulge = Offset(5, 12.9);
  static const Offset _stemFoot = Offset(12, 19.4);
  static const Rect _chaliceFoot = Rect.fromLTRB(7.4, 19.6, 16.6, 22.2);
  static const Radius _chaliceFootCorner = Radius.circular(1.3);

  final Color color;
  final bool filled;

  const KodasChalicePainter({required this.color, required this.filled});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _viewBox, size.height / _viewBox);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final cross = Path()
      ..addPolygon(_crossUpright, false)
      ..addPolygon(_crossBeam, false);
    final cup = Path()
      ..moveTo(_cupRimLeft.dx, _cupRimLeft.dy)
      ..lineTo(_cupRimRight.dx, _cupRimRight.dy)
      ..cubicTo(
        _cupRightBulge.dx,
        _cupRightBulge.dy,
        _cupRightTaper.dx,
        _cupRightTaper.dy,
        _cupBase.dx,
        _cupBase.dy,
      )
      ..cubicTo(
        _cupLeftTaper.dx,
        _cupLeftTaper.dy,
        _cupLeftBulge.dx,
        _cupLeftBulge.dy,
        _cupRimLeft.dx,
        _cupRimLeft.dy,
      )
      ..close();
    final stem = Path()..addPolygon(const [_cupBase, _stemFoot], false);

    canvas
      ..drawPath(cross, stroke)
      ..drawPath(cup, filled ? fill : stroke)
      ..drawPath(cup, stroke)
      ..drawPath(stem, stroke)
      ..drawRRect(
        RRect.fromRectAndRadius(_chaliceFoot, _chaliceFootCorner),
        fill,
      );
  }

  @override
  bool shouldRepaint(KodasChalicePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.filled != filled;
}
