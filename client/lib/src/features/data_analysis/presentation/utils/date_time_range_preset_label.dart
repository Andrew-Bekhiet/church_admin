import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';

extension DateTimeRangePresetLabel on DateTimeRangePreset {
  String labelIn(Translations texts) {
    final presets = texts.dataAnalysis.rangeSelector;

    return switch (this) {
      TodayDateTimeRangePreset() => presets.today,
      SingleDayDateTimeRangePreset() => presets.singleDay,
      PastMonthDateTimeRangePreset() => presets.pastMonth,
      PastQuarterDateTimeRangePreset() => presets.pastQuarter,
      PastYearDateTimeRangePreset() => presets.pastYear,
      CustomDateTimeRangePreset() => presets.custom,
    };
  }
}
