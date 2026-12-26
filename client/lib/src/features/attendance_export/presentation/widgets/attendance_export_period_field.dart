import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceExportPeriodField extends StatelessWidget {
  final DateTimeRangePreset period;
  final Set<DateTime> heldDays;
  final Color? heldDayColor;
  final ValueChanged<DateTimeRangePreset> onChanged;

  const AttendanceExportPeriodField({
    required this.period,
    required this.heldDays,
    required this.onChanged,
    this.heldDayColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final dateFormat = DateFormat.yMMMEd('ar-EG');
    final type = AttendanceExportPeriodType.of(period);
    final DateTimeRange(:start, :end) = period.range;

    return Column(
      children: [
        InputDecorator(
          decoration: const InputDecoration(labelText: 'الفترة'),
          child: DropdownButtonHideUnderline(
            child: DropdownButton(
              key: AttendanceExportPeriodFieldKeys.type,
              value: type,
              isExpanded: true,
              isDense: true,
              style: textTheme.titleMedium,
              items: [
                for (final type in AttendanceExportPeriodType.values)
                  DropdownMenuItem(
                    key: AttendanceExportPeriodFieldKeys.typeOptionFor(type),
                    value: type,
                    child: Text(type.label),
                  ),
              ],
              onChanged: (type) {
                if (type != null) _changeType(context, type);
              },
            ),
          ),
        ),
        ListTile(
          key: AttendanceExportPeriodFieldKeys.dates,
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            type == AttendanceExportPeriodType.singleDay
                ? Symbols.calendar_month
                : Symbols.date_range,
          ),
          title: Text(
            type == AttendanceExportPeriodType.singleDay
                ? dateFormat.format(start)
                : 'من ${dateFormat.format(start)}\nإلى ${dateFormat.format(end)}',
          ),
          trailing: type.hasEditableDates ? const Icon(Symbols.edit) : null,
          onTap: type.hasEditableDates ? () => _pickDates(context, type) : null,
        ),
      ],
    );
  }

  void _changeType(BuildContext context, AttendanceExportPeriodType type) {
    switch (type) {
      case AttendanceExportPeriodType.singleDay:
        _changeToSingleDay(period.range.end);

      case AttendanceExportPeriodType.pastMonth:
        onChanged(PastMonthDateTimeRangePreset());

      case AttendanceExportPeriodType.pastQuarter:
        onChanged(PastQuarterDateTimeRangePreset());

      case AttendanceExportPeriodType.pastYear:
        onChanged(PastYearDateTimeRangePreset());

      case AttendanceExportPeriodType.custom:
        unawaited(_pickDates(context, type));
    }
  }

  void _changeToSingleDay(DateTime day) => onChanged(
    CustomDateTimeRangePreset(
      range: DateTimeRange(start: day, end: day),
    ),
  );

  Future<void> _pickDates(
    BuildContext context,
    AttendanceExportPeriodType type,
  ) async {
    if (type == AttendanceExportPeriodType.singleDay) {
      final day = await AttendanceDayPicker.show(
        context,
        initialDay: period.range.start,
        recordedDays: heldDays,
        indicatorColor: heldDayColor,
      );
      if (day != null && context.mounted) _changeToSingleDay(day);

      return;
    }

    final range = await DateRangePicker.show(
      context,
      initialRange: period.range,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (range != null && context.mounted) {
      onChanged(CustomDateTimeRangePreset(range: range));
    }
  }
}

abstract final class AttendanceExportPeriodFieldKeys extends WidgetKeys {
  static const Key type = ValueKey((AttendanceExportPeriodFieldKeys, #type));
  static const Key dates = ValueKey((AttendanceExportPeriodFieldKeys, #dates));

  static Key typeOptionFor(AttendanceExportPeriodType type) =>
      ValueKey((AttendanceExportPeriodFieldKeys, #typeOptionFor, type));
}
