import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:church_admin/src/core/utils/calendar_dialog_size.dart';
import 'package:church_admin/src/core/widgets/calendar_dialog_action.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

abstract final class DateRangePicker {
  /// One chosen day is the range of that day; null when none was chosen.
  static Future<DateTimeRange?> show(
    BuildContext context, {
    required DateTimeRange? initialRange,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    final localizations = MaterialLocalizations.of(context);
    final result = await showCalendarDatePicker2Dialog(
      context: context,
      dialogSize: context.calendarDialogSize,
      config: CalendarDatePicker2WithActionButtonsConfig(
        calendarType: CalendarDatePicker2Type.range,
        firstDate: firstDate,
        lastDate: lastDate,
        okButton: CalendarDialogAction(
          key: CalendarDialogActionKeys.confirm,
          label: localizations.okButtonLabel,
        ),
        cancelButton: CalendarDialogAction(
          key: CalendarDialogActionKeys.cancel,
          label: localizations.cancelButtonLabel,
        ),
      ),
      value: [initialRange?.start, initialRange?.end],
      builder: (_, dialog) => KeyedSubtree(
        key: DateRangePickerKeys.dialog,
        child: dialog ?? const SizedBox.shrink(),
      ),
    );

    final pickedDays = result?.nonNulls.toList() ?? const [];
    if (pickedDays.isEmpty) return null;

    return DateTimeRange(start: pickedDays.min, end: pickedDays.max);
  }
}

abstract final class DateRangePickerKeys extends WidgetKeys {
  static const Key dialog = ValueKey((DateRangePickerKeys, #dialog));
}
