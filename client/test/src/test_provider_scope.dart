import 'package:church_admin/src/core/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Gives the widgets under test the container that a test set up with
/// [initGlobalProviderContainer], as main.dart does for the app.
class TestProviderScope extends StatelessWidget {
  final Widget child;

  const TestProviderScope({required this.child, super.key});

  @override
  Widget build(BuildContext context) => UncontrolledProviderScope(
    container: globalProviderContainer,
    child: child,
  );
}
