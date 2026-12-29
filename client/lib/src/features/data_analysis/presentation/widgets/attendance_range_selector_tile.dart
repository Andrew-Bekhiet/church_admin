import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/calendar_dialog_size.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/custom_range_pick_outcome.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:collection/collection.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceRangeSelectorTile extends StatelessWidget {
  final DateTimeRangePreset preset;
  final ValueChanged<DateTimeRangePreset> onChanged;

  DateTimeRange get _range => preset.range;

  const AttendanceRangeSelectorTile({
    required this.preset,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).dataAnalysis;
    final dateFormat = DateFormat.yMMMEd('ar-EG');
    final textTheme = TextTheme.of(context);

    return ListTile(
      title: Text(texts.rangeSelector.title, style: textTheme.titleMedium),
      subtitle: Text(
        texts.rangeSelector.subtitle(
          start: dateFormat.format(_range.start),
          end: dateFormat.format(_range.end),
        ),
        style: textTheme.bodyMedium,
      ),
      trailing: DropdownMenu<DateTimeRangePreset?>(
        width: 200,
        initialSelection: preset,
        selectOnly: true,
        textStyle: textTheme.titleMedium,
        onSelected: (selectedPreset) async {
          // Both the picker entry (null when a standard preset is selected) and
          // the currently-selected custom preset re-open the date picker.
          if (selectedPreset == null ||
              selectedPreset is CustomDateTimeRangePreset) {
            await _pickCustomRange(context);

            return;
          }

          _maybeTrackRangeSelect(selectedPreset);
          onChanged(selectedPreset);
        },
        dropdownMenuEntries: [
          DropdownMenuEntry(
            value: TodayDateTimeRangePreset(),
            label: texts.rangeSelector.today,
          ),
          DropdownMenuEntry(
            value: PastMonthDateTimeRangePreset(),
            label: texts.rangeSelector.pastMonth,
          ),
          DropdownMenuEntry(
            value: PastQuarterDateTimeRangePreset(),
            label: texts.rangeSelector.pastQuarter,
          ),
          DropdownMenuEntry(
            value: PastYearDateTimeRangePreset(),
            label: texts.rangeSelector.pastYear,
          ),
          DropdownMenuEntry(
            // Carrying the active custom preset makes this entry match
            // `initialSelection` so it renders as selected; a standard preset
            // leaves it null so tapping it opens the picker.
            value: preset is CustomDateTimeRangePreset ? preset : null,
            label: texts.rangeSelector.custom,
            leadingIcon: const Icon(Icons.date_range, size: 18),
          ),
        ],
      ),
    );
  }

  void _maybeTrackRangeSelect(DateTimeRangePreset selectedPreset) {
    if (selectedPreset == preset) return;

    AnalyticsService.I.track(AnalysisRangeSelect(selectedPreset));
  }

  Future<void> _pickCustomRange(BuildContext context) async {
    final rslt = await showCalendarDatePicker2Dialog(
      context: context,
      dialogSize: context.calendarDialogSize,
      config: CalendarDatePicker2WithActionButtonsConfig(
        calendarType: CalendarDatePicker2Type.range,
        firstDate: DateTime(2000),
        lastDate: DateTime.now(),
      ),
      value: [_range.start, _range.end],
    );
    final outcome = switch (rslt?.nonNulls.toList()) {
      final picked? && [_, _, ...] => CustomRangePicked(
        DateTimeRange(start: picked.min, end: picked.max),
      ),
      _ => const CustomRangePickCancelled(),
    };

    AnalyticsService.I.track(AnalysisCustomRangePick(outcome));

    if (outcome case CustomRangePicked(:final range)) {
      onChanged(CustomDateTimeRangePreset(range: range));
    }
  }
}
