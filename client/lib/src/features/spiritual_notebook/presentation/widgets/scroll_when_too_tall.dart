import 'package:material_ui/material_ui.dart';

/// Fills the height it is given, and scrolls when [child] is taller.
class ScrollWhenTooTall extends StatelessWidget {
  final Widget child;

  const ScrollWhenTooTall({required this.child, super.key});

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [SliverFillRemaining(hasScrollBody: false, child: child)],
  );
}
