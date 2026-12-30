import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/date_range_picker.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_day_picker.dart';
import 'package:church_admin/src/features/attendance_export/presentation/utils/date_time_range_in_words.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/presentation/utils/date_time_range_preset_label.dart';
import 'package:church_admin/src/features/data_analysis/utils/date_time_range_single_day.dart';
import 'package:clock/clock.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceExportPeriodField extends StatelessWidget {
  final DateTimeRangePreset period;
  final Set<DateTime> heldDays;
  final Color? heldDayColor;
  final ValueChanged<DateTimeRangePreset> onChanged;

  DateTimeRangePreset get _periodWithOneDayAsSingleDay =>
      period.range.isSingleDay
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
    final texts = Translations.of(context);
    final selected = _periodWithOneDayAsSingleDay;
    final hasDatesToChoose = _hasDatesToChoose(selected);

    return Column(
      children: [
        InputDecorator(
          decoration: InputDecoration(
            labelText: texts.attendanceExport.period.label,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<DateTimeRangePreset>(
              key: AttendanceExportPeriodFieldKeys.preset,
              value: selected,
              isExpanded: true,
              isDense: true,
              style: TextTheme.of(context).titleMedium,
              items:
                  [
                    SingleDayDateTimeRangePreset(day: period.range.end),
                    PastMonthDateTimeRangePreset(),
                    PastQuarterDateTimeRangePreset(),
                    PastYearDateTimeRangePreset(),
                    CustomDateTimeRangePreset(range: period.range),
                  ].map((option) {
                    final isSelectedPresetType =
                        option.runtimeType == selected.runtimeType;

                    return DropdownMenuItem(
                      key: AttendanceExportPeriodFieldKeys.optionFor(option),
                      value: isSelectedPresetType ? selected : option,
                      child: Text(option.labelIn(texts)),
                    );
                  }).toList(),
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
          title: Text(period.range.inWordsOf(texts)),
          trailing: hasDatesToChoose ? const Icon(Symbols.edit) : null,
          onTap: hasDatesToChoose
              ? () => unawaited(_maybePickDates(context, selected))
              : null,
        ),
      ],
    );
  }

  bool _hasDatesToChoose(DateTimeRangePreset preset) => switch (preset) {
    SingleDayDateTimeRangePreset() || CustomDateTimeRangePreset() => true,
    TodayDateTimeRangePreset() ||
    PastMonthDateTimeRangePreset() ||
    PastQuarterDateTimeRangePreset() ||
    PastYearDateTimeRangePreset() => false,
  };

  Future<void> _maybePickDates(
    BuildContext context,
    DateTimeRangePreset preset,
  ) async {
    if (preset case SingleDayDateTimeRangePreset(:final day)) {
      await _pickDay(context, day);
    } else if (preset case CustomDateTimeRangePreset(:final range)) {
      await _pickRange(context, range);
    }
  }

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
