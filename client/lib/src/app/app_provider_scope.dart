import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Gives the app the container that start-up filled, and disposes it with the
/// widget tree.
class AppProviderScope extends StatefulWidget {
  final ProviderContainer container;
  final Widget child;

  const AppProviderScope({
    required this.container,
    required this.child,
    super.key,
  });

  @override
  State<AppProviderScope> createState() => _AppProviderScopeState();
}

class _AppProviderScopeState extends State<AppProviderScope> {
  @override
  Widget build(BuildContext context) => UncontrolledProviderScope(
    container: widget.container,
    child: widget.child,
  );

  @override
  void dispose() {
    widget.container.dispose();
    super.dispose();
  }
}
