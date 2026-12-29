import 'package:church_admin/src/app/app_provider_scope.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Gives the widgets under test the container that a test set up with
/// [initGlobalProviderContainer], as main.dart does for the app.
class TestProviderScope extends StatelessWidget {
  final Widget child;
  final bool _isScopeOfApp;

  const TestProviderScope({required this.child, super.key})
    : _isScopeOfApp = false;

  /// For the whole app: its services end with the widget tree.
  const TestProviderScope.ofApp({required this.child, super.key})
    : _isScopeOfApp = true;

  @override
  Widget build(BuildContext context) => _isScopeOfApp
      ? AppProviderScope(container: globalProviderContainer, child: child)
      : UncontrolledProviderScope(
          container: globalProviderContainer,
          child: child,
        );
}
