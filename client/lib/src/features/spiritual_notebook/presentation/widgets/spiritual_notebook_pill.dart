import 'package:material_ui/material_ui.dart';

class SpiritualNotebookPill extends StatelessWidget {
  final Color color;
  final BorderSide border;
  final Widget child;
  final Key? pillKey;

  const SpiritualNotebookPill({
    required this.color,
    required this.child,
    this.border = BorderSide.none,
    this.pillKey,
    super.key,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    key: pillKey,
    decoration: ShapeDecoration(
      color: color,
      shape: StadiumBorder(side: border),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 2,
      ),
      child: child,
    ),
  );
}
