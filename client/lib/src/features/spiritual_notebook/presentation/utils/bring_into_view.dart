import 'package:material_ui/material_ui.dart';

extension BringIntoView on GlobalKey {
  /// Focus would not do it: only a text field scrolls to itself. After the
  /// frame, so that what has just appeared is measured.
  Future<void> bringIntoView({double alignment = 1}) async {
    await WidgetsBinding.instance.endOfFrame;
    if (currentContext case final shown? when shown.mounted) {
      await Scrollable.ensureVisible(shown, alignment: alignment);
    }
  }
}
