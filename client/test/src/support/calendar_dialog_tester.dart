import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Works the open calendar dialog, whose own buttons and days have no keys.
extension CalendarDialogTester on WidgetTester {
  MaterialLocalizations get _localizations =>
      MaterialLocalizations.of(element(find.byType(Dialog)));

  Future<void> chooseDays(List<int> days) async {
    for (final day in days) {
      await tap(find.text(_localizations.formatDecimal(day)));
      await pumpAndSettle();
    }
  }

  Future<void> confirmCalendar() => _press(_localizations.okButtonLabel);

  Future<void> cancelCalendar() => _press(_localizations.cancelButtonLabel);

  Future<void> _press(String label) async {
    await tap(find.text(label.toUpperCase()));
    await pumpAndSettle();
  }
}
