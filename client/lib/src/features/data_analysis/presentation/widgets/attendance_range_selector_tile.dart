import 'package:church_admin/church_admin.dart';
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
    final dateFormat = DateFormat.yMMMEd('ar-EG');
    final textTheme = TextTheme.of(context);

    return ListTile(
      title: Text('تحليل الحضور خلال الفترة', style: textTheme.titleMedium),
      subtitle: Text(
        '${dateFormat.format(_range.start)}\nإلى ${dateFormat.format(_range.end)}',
        style: textTheme.bodyMedium,
      ),
      trailing: DropdownMenu<DateTimeRangePreset?>(
        key: AttendanceRangeSelectorTileKeys.period,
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
          DropdownMenuEntry(value: TodayDateTimeRangePreset(), label: 'اليوم'),
          DropdownMenuEntry(
            value: PastMonthDateTimeRangePreset(),
            label: 'الشهر الماضي',
          ),
          DropdownMenuEntry(
            value: PastQuarterDateTimeRangePreset(),
            label: 'الـ٣ شهور الماضية',
          ),
          DropdownMenuEntry(
            value: PastYearDateTimeRangePreset(),
            label: 'العام الماضي',
          ),
          DropdownMenuEntry(
            // Carrying the active custom preset makes this entry match
            // `initialSelection` so it renders as selected; a standard preset
            // leaves it null so tapping it opens the picker.
            value: preset is CustomDateTimeRangePreset ? preset : null,
            label: 'فترة مخصصة',
            labelWidget: const Text(
              'فترة مخصصة',
              key: AttendanceRangeSelectorTileKeys.customOption,
            ),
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
    final range = await DateRangePicker.show(
      context,
      initialRange: _range,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    AnalyticsService.I.track(
      AnalysisCustomRangePick(switch (range) {
        final range? => CustomRangePicked(range),
        null => const CustomRangePickCancelled(),
      }),
    );

    if (range != null) onChanged(CustomDateTimeRangePreset(range: range));
  }
}

abstract final class AttendanceRangeSelectorTileKeys extends WidgetKeys {
  static const Key period = ValueKey((
    AttendanceRangeSelectorTileKeys,
    #period,
  ));
  static const Key customOption = ValueKey((
    AttendanceRangeSelectorTileKeys,
    #customOption,
  ));
}
