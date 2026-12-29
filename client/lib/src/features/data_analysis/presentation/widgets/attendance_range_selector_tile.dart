import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/date_range_picker.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/custom_range_pick_outcome.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/presentation/utils/date_time_range_preset_label.dart';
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
    final texts = Translations.of(context);
    final dateFormat = DateFormat.yMMMEd('ar-EG');
    final textTheme = TextTheme.of(context);
    final customPreset = CustomDateTimeRangePreset(range: _range);

    return ListTile(
      title: Text(
        texts.dataAnalysis.rangeSelector.title,
        style: textTheme.titleMedium,
      ),
      subtitle: Text(
        texts.dataAnalysis.rangeSelector.subtitle(
          start: dateFormat.format(_range.start),
          end: dateFormat.format(_range.end),
        ),
        style: textTheme.bodyMedium,
      ),
      trailing: DropdownMenu<DateTimeRangePreset>(
        key: AttendanceRangeSelectorTileKeys.period,
        width: 200,
        initialSelection: switch (preset) {
          SingleDayDateTimeRangePreset() ||
          CustomDateTimeRangePreset() => customPreset,
          _ => preset,
        },
        selectOnly: true,
        textStyle: textTheme.titleMedium,
        onSelected: (selectedPreset) async {
          switch (selectedPreset) {
            case null:
              return;

            case CustomDateTimeRangePreset():
              await _pickCustomRange(context);

            default:
              _maybeTrackRangeSelect(selectedPreset);
              onChanged(selectedPreset);
          }
        },
        dropdownMenuEntries:
            [
              TodayDateTimeRangePreset(),
              PastMonthDateTimeRangePreset(),
              PastQuarterDateTimeRangePreset(),
              PastYearDateTimeRangePreset(),
              customPreset,
            ].map((option) {
              final isCustomPreset = option is CustomDateTimeRangePreset;

              return DropdownMenuEntry(
                value: option,
                label: option.labelIn(texts),
                labelWidget: Text(
                  option.labelIn(texts),
                  key: AttendanceRangeSelectorTileKeys.optionFor(option),
                ),
                leadingIcon: isCustomPreset
                    ? const Icon(Icons.date_range, size: 18)
                    : null,
              );
            }).toList(),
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

  static Key optionFor(DateTimeRangePreset preset) => ValueKey((
    AttendanceRangeSelectorTileKeys,
    #optionFor,
    preset.runtimeType,
  ));
}
