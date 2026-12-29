import 'package:church_admin/src/core/widgets/calendar_dialog_action.dart';
import 'package:church_admin/src/core/widgets/date_range_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../shown_texts.dart';

extension CalendarDialogTester on WidgetTester {
  /// The calendar package draws the days and gives them no keys.
  Future<void> chooseDays(List<int> days) async {
    final dialog = find.byKey(DateRangePickerKeys.dialog);
    final localizations = MaterialLocalizations.of(element(dialog));
    final selectableDays = find.descendant(
      of: dialog,
      matching: find.byType(InkResponse),
    );
    for (final day in days) {
      final dayCell = selectableDays.at(day - 1);
      expect(textIn(dayCell), localizations.formatDecimal(day));

      await tap(dayCell);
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
