import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

abstract final class DateRangePicker {
  static const double _dialogHeight = 410;
  static const double _dialogMargin = 16;

  /// One chosen day is the range of that day; null when none was chosen.
  static Future<DateTimeRange?> show(
    BuildContext context, {
    required DateTimeRange? initialRange,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    final result = await showCalendarDatePicker2Dialog(
      context: context,
      dialogSize: Size(
        MediaQuery.widthOf(context) - _dialogMargin,
        _dialogHeight,
      ),
      config: CalendarDatePicker2WithActionButtonsConfig(
        calendarType: CalendarDatePicker2Type.range,
        firstDate: firstDate,
        lastDate: lastDate,
      ),
      value: [initialRange?.start, initialRange?.end],
    );

    final pickedDays = result?.nonNulls.toList() ?? const [];
    if (pickedDays.isEmpty) return null;

    return DateTimeRange(start: pickedDays.min, end: pickedDays.max);
  }
}
