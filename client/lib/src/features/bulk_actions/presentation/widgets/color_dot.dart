import 'package:material_ui/material_ui.dart';

class ColorDot extends StatelessWidget {
  final double size;
  final Color color;

  const ColorDot({
    required this.size,
    required this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: ShapeDecoration(color: color, shape: const CircleBorder()),
    ),
  );
}
