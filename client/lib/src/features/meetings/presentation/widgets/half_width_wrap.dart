import 'package:material_ui/material_ui.dart';

class HalfWidthWrap extends StatelessWidget {
  static const double _gap = 12;

  final List<Widget> children;

  const HalfWidthWrap({required this.children, super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Wrap(
        spacing: _gap,
        runSpacing: _gap,
        children: [
          for (final child in children)
            ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: (constraints.maxWidth - _gap) / 2,
                maxWidth: constraints.maxWidth,
              ),
              child: IntrinsicWidth(child: child),
            ),
        ],
      ),
    );
  }
}
