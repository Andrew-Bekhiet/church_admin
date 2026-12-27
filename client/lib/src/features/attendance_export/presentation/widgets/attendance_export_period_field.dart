import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance_export/utils/date_time_range_in_words.dart';
import 'package:clock/clock.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceExportPeriodField extends StatelessWidget {
  final DateTimeRangePreset period;
  final Set<DateTime> heldDays;
  final Color? heldDayColor;
  final ValueChanged<DateTimeRangePreset> onChanged;

  /// Any period of one day is shown as «يوم واحد», however it was chosen.
  DateTimeRangePreset get _selected => period.range.isSingleDay
      ? SingleDayDateTimeRangePreset(day: period.range.start)
      : period;

  const AttendanceExportPeriodField({
    required this.period,
    required this.heldDays,
    required this.onChanged,
    this.heldDayColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final editDates = _dateEditorFor(context, selected);

    return Column(
      children: [
        InputDecorator(
          decoration: const InputDecoration(labelText: 'الفترة'),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<DateTimeRangePreset>(
              key: AttendanceExportPeriodFieldKeys.preset,
              value: selected,
              isExpanded: true,
              isDense: true,
              style: TextTheme.of(context).titleMedium,
              items: [
                for (final option in [
                  SingleDayDateTimeRangePreset(day: period.range.end),
                  PastMonthDateTimeRangePreset(),
                  PastQuarterDateTimeRangePreset(),
                  PastYearDateTimeRangePreset(),
                  CustomDateTimeRangePreset(range: period.range),
                ])
                  DropdownMenuItem(
                    key: AttendanceExportPeriodFieldKeys.optionFor(option),
                    // A past period built after midnight is not equal to the
                    // one chosen before it.
                    value: option.runtimeType == selected.runtimeType
                        ? selected
                        : option,
                    child: Text(option.label),
                  ),
              ],
              onChanged: (preset) => switch (preset) {
                null => null,
                CustomDateTimeRangePreset(:final range) => unawaited(
                  _pickRange(context, range),
                ),
                _ => onChanged(preset),
              },
            ),
          ),
        ),
        ListTile(
          key: AttendanceExportPeriodFieldKeys.dates,
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            period.range.isSingleDay
                ? Symbols.calendar_month
                : Symbols.date_range,
          ),
          title: Text(period.range.inWords),
          trailing: editDates == null ? null : const Icon(Symbols.edit),
          onTap: editDates,
        ),
      ],
    );
  }

  /// Null for a period that has no dates of its own to choose.
  VoidCallback? _dateEditorFor(
    BuildContext context,
    DateTimeRangePreset preset,
  ) => switch (preset) {
    SingleDayDateTimeRangePreset(:final day) => () => unawaited(
      _pickDay(context, day),
    ),
    CustomDateTimeRangePreset(:final range) => () => unawaited(
      _pickRange(context, range),
    ),
    TodayDateTimeRangePreset() ||
    PastMonthDateTimeRangePreset() ||
    PastQuarterDateTimeRangePreset() ||
    PastYearDateTimeRangePreset() => null,
  };

  Future<void> _pickDay(BuildContext context, DateTime initialDay) async {
    final day = await AttendanceDayPicker.show(
      context,
      initialDay: initialDay,
      recordedDays: heldDays,
      indicatorColor: heldDayColor,
    );
    if (day == null || !context.mounted) return;

    onChanged(SingleDayDateTimeRangePreset(day: day));
  }

  Future<void> _pickRange(
    BuildContext context,
    DateTimeRange initialRange,
  ) async {
    final range = await DateRangePicker.show(
      context,
      initialRange: initialRange,
      firstDate: DateTime(2000),
      lastDate: clock.now(),
    );
    if (range == null || !context.mounted) return;

    onChanged(
      range.isSingleDay
          ? SingleDayDateTimeRangePreset(day: range.start)
          : CustomDateTimeRangePreset(range: range),
    );
  }
}

abstract final class AttendanceExportPeriodFieldKeys extends WidgetKeys {
  static const Key preset = ValueKey((
    AttendanceExportPeriodFieldKeys,
    #preset,
  ));
  static const Key dates = ValueKey((AttendanceExportPeriodFieldKeys, #dates));

  static Key optionFor(DateTimeRangePreset preset) => ValueKey((
    AttendanceExportPeriodFieldKeys,
    #optionFor,
    preset.runtimeType,
  ));
}
