import 'package:material_ui/material_ui.dart';

class AttendanceCheckPainter extends CustomPainter {
  static const double _viewBox = 24;
  static const double _strokeWidth = 1.6;
  static const Offset _opticalCenterShift = Offset(1.1, 0.8);
  static const Offset _headCenter = Offset(9.5, 7.6);
  static const double _headRadius = 3.6;
  static const Offset _shoulderLeftFoot = Offset(3, 20);
  static const Offset _shoulderLeftRise = Offset(3, 16.4);
  static const Offset _shoulderLeftCurve = Offset(5.9, 13.9);
  static const Offset _shoulderTop = Offset(9.5, 13.9);
  static const Offset _shoulderRightCurve = Offset(10.9, 13.9);
  static const Offset _shoulderRightFall = Offset(12.2, 14.3);
  static const Offset _shoulderRightEnd = Offset(13.2, 15);
  static const List<Offset> _check = [
    Offset(14.6, 18.2),
    Offset(16.8, 20.3),
    Offset(21, 15.8),
  ];

  final Color color;

  const AttendanceCheckPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / _viewBox, size.height / _viewBox)
      ..translate(_opticalCenterShift.dx, _opticalCenterShift.dy);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final shoulders = Path()
      ..moveTo(_shoulderLeftFoot.dx, _shoulderLeftFoot.dy)
      ..cubicTo(
        _shoulderLeftRise.dx,
        _shoulderLeftRise.dy,
        _shoulderLeftCurve.dx,
        _shoulderLeftCurve.dy,
        _shoulderTop.dx,
        _shoulderTop.dy,
      )
      ..cubicTo(
        _shoulderRightCurve.dx,
        _shoulderRightCurve.dy,
        _shoulderRightFall.dx,
        _shoulderRightFall.dy,
        _shoulderRightEnd.dx,
        _shoulderRightEnd.dy,
      );
    final check = Path()..addPolygon(_check, false);

    canvas
      ..drawCircle(_headCenter, _headRadius, stroke)
      ..drawPath(shoulders, stroke)
      ..drawPath(check, stroke);
  }

  @override
  bool shouldRepaint(AttendanceCheckPainter oldDelegate) =>
      oldDelegate.color != color;
}
