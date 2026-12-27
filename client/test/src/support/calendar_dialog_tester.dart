import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

extension CalendarDialogTester on WidgetTester {
  /// The calendar package draws the days and gives them no keys.
  Future<void> chooseDays(List<int> days) async {
    final dialog = find.byKey(DateRangePickerKeys.dialog);
    final localizations = MaterialLocalizations.of(element(dialog));
    for (final day in days) {
      await tap(
        find.descendant(
          of: dialog,
          matching: find.text(localizations.formatDecimal(day)),
        ),
      );
      await pumpAndSettle();
    }
  }

  Future<void> confirmCalendar() => _press(CalendarDialogActionKeys.confirm);

  Future<void> cancelCalendar() => _press(CalendarDialogActionKeys.cancel);

  Future<void> _press(Key action) async {
    await tap(find.byKey(action));
    await pumpAndSettle();
  }
}
