import 'package:material_ui/material_ui.dart';

extension CurrentRoute on BuildContext {
  /// Whether it is mounted and nothing is over its route.
  bool get isCurrentRoute => mounted && (ModalRoute.isCurrentOf(this) ?? false);

  /// A second activation in the same frame would close what is under.
  void popIfCurrent<T extends Object?>([T? result]) {
    if (!isCurrentRoute) return;
    Navigator.of(this).pop(result);
  }
}
