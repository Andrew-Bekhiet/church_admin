import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/medal_art_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The boards' medal art (`Member.dc.html`'s «الأوسمة»): a disc with a
/// ribbon under it, drawn on a 24-unit square.
class ServantMedalArtPainter extends CustomPainter {
  /// Where the disc's centre sits in the art's box: where a lock goes.
  static const Alignment discAlignment = Alignment(0, -0.25);

  static const double _viewBox = 24;
  static const Offset _discCenter = Offset(12, 9);
  static const double _discRadius = 6;
  static const double _outlineWidth = 1.5;
  static const List<Offset> _ribbon = [
    Offset(8.5, 13.5),
    Offset(7, 21),
    Offset(12, 18.5),
    Offset(17, 21),
    Offset(15.5, 13.5),
  ];

  final MedalArtColors colors;

  /// Draws only the outline, for a medal not earned yet.
  final bool outlined;

  const ServantMedalArtPainter({required this.colors, this.outlined = false});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _viewBox, size.height / _viewBox);

    final style = outlined ? PaintingStyle.stroke : PaintingStyle.fill;
    final disc = Path()
      ..addOval(Rect.fromCircle(center: _discCenter, radius: _discRadius));
    final ribbon = Path()..addPolygon(_ribbon, true);

    canvas
      ..drawPath(
        outlined
            ? Path.combine(PathOperation.difference, ribbon, disc)
            : ribbon,
        Paint()
          ..color = colors.ribbon
          ..style = style
          ..strokeWidth = _outlineWidth,
      )
      ..drawPath(
        disc,
        Paint()
          ..color = colors.disc
          ..style = style
          ..strokeWidth = _outlineWidth,
      );
  }

  @override
  bool shouldRepaint(ServantMedalArtPainter oldDelegate) =>
      oldDelegate.colors != colors || oldDelegate.outlined != outlined;
}
