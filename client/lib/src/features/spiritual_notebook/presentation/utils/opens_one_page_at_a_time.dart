import 'package:material_ui/material_ui.dart';

/// The router pushes a moment after a tap, so the page still looks current to
/// a second tap: only a flag keeps the same page from opening twice.
mixin OpensOnePageAtATime<W extends StatefulWidget> on State<W> {
  bool _isPageOpen = false;

  /// Runs [open] unless a page it opened is still up; [onClosed] then gets
  /// that page's answer, if this state is still there.
  Future<void> openPageUnlessOneIsOpen<T>(
    Future<T?> Function() open, {
    Future<void> Function(T? result)? onClosed,
  }) async {
    if (_isPageOpen) return;
    _isPageOpen = true;
    final T? result;
    try {
      result = await open();
    } finally {
      _isPageOpen = false;
    }
    if (mounted) await onClosed?.call(result);
  }
}
