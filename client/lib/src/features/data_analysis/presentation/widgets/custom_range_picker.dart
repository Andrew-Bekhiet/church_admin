import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

abstract final class CustomRangePicker {
  static Future<CustomRangePickOutcome> show(
    BuildContext context,
    DateTimeRange initialRange,
  ) async {
    final result = await showCalendarDatePicker2Dialog(
      context: context,
      dialogSize: Size(MediaQuery.widthOf(context) - 16, 410),
      config: CalendarDatePicker2WithActionButtonsConfig(
        calendarType: CalendarDatePicker2Type.range,
        firstDate: DateTime(2000),
        lastDate: DateTime.now(),
      ),
      value: [initialRange.start, initialRange.end],
    );

    return switch (result?.nonNulls.toList()) {
      final picked? when picked.length >= 2 => CustomRangePicked(
        DateTimeRange(start: picked.min, end: picked.max),
      ),
      _ => const CustomRangePickCancelled(),
    };
  }
}
