import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A minus and a plus button around a number; a null callback turns its
/// button off.
class NotebookStepper extends StatelessWidget {
  /// The number, or the field it is typed in.
  final Widget child;
  final Key decrementKey;
  final Key incrementKey;
  final String decrementTooltip;
  final String incrementTooltip;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final CrossAxisAlignment crossAxisAlignment;

  const NotebookStepper({
    required this.child,
    required this.decrementKey,
    required this.incrementKey,
    required this.decrementTooltip,
    required this.incrementTooltip,
    required this.onDecrement,
    required this.onIncrement,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: crossAxisAlignment,
    spacing: 8,
    children: [
      IconButton(
        key: decrementKey,
        tooltip: decrementTooltip,
        icon: const Icon(Symbols.remove),
        onPressed: onDecrement,
      ),
      child,
      IconButton(
        key: incrementKey,
        tooltip: incrementTooltip,
        icon: const Icon(Symbols.add),
        onPressed: onIncrement,
      ),
    ],
  );
}
