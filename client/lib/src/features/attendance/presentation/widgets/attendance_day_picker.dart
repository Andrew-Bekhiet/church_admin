import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

/// A calendar up to today with a dot on every day attendance was recorded.
abstract final class AttendanceDayPicker {
  static Future<DateTime?> show(
    BuildContext context, {
    required DateTime initialDay,
    Set<DateTime> recordedDays = const {},
    Color? indicatorColor,
  }) async {
    final now = clock.now();
    final localizations = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final effectiveIndicatorColor = indicatorColor ?? colorScheme.primary;

    final result = await showCalendarDatePicker2Dialog(
      context: context,
      value: [initialDay],
      dialogSize: Size(MediaQuery.widthOf(context) - 16, 410),
      config: CalendarDatePicker2WithActionButtonsConfig(
        calendarType: CalendarDatePicker2Type.single,
        firstDate: now.subtract(const Duration(days: 365 * 10)),
        lastDate: now,
        currentDate: now,
        selectedDayHighlightColor: colorScheme.primary,
        controlsHeight: 44,
        okButton: CalendarDialogAction(
          key: CalendarDialogActionKeys.confirm,
          label: localizations.okButtonLabel,
        ),
        cancelButton: CalendarDialogAction(
          key: CalendarDialogActionKeys.cancel,
          label: localizations.cancelButtonLabel,
        ),
        controlsTextStyle: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: colorScheme.onSurface,
        ),
        weekdayLabelTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
        dayTextStyle: textTheme.bodyLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
        selectedDayTextStyle: textTheme.bodyLarge?.copyWith(
          color: colorScheme.onPrimary,
          fontWeight: FontWeight.bold,
        ),
        todayTextStyle: textTheme.bodyLarge?.copyWith(
          color: colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
        disabledDayTextStyle: textTheme.bodyLarge?.copyWith(
          color: colorScheme.onSurface.withValues(alpha: 0.38),
        ),
        dayBuilder:
            ({
              required date,
              decoration,
              isDisabled,
              isSelected,
              isToday,
              textStyle,
            }) {
              final dayOnly = DateUtils.dateOnly(date);
              if (!recordedDays.contains(dayOnly)) return null;

              return CalendarDayWithIndicatorWidget(
                date: dayOnly,
                isSelected: isSelected ?? false,
                indicatorColor: isSelected ?? false
                    ? colorScheme.onPrimary
                    : effectiveIndicatorColor,
                textStyle: textStyle,
                decoration: decoration,
              );
            },
      ),
    );

    return result?.singleOrNull;
  }
}
