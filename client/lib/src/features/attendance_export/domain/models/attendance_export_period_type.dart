import 'package:church_admin/church_admin.dart';

enum AttendanceExportPeriodType {
  singleDay('يوم واحد'),
  pastMonth('الشهر الماضي'),
  pastQuarter('الـ٣ شهور الماضية'),
  pastYear('العام الماضي'),
  custom('فترة مخصصة');

  static AttendanceExportPeriodType of(DateTimeRangePreset period) =>
      switch (period) {
        _ when period.range.isSingleDay => singleDay,
        TodayDateTimeRangePreset() => singleDay,
        PastMonthDateTimeRangePreset() => pastMonth,
        PastQuarterDateTimeRangePreset() => pastQuarter,
        PastYearDateTimeRangePreset() => pastYear,
        CustomDateTimeRangePreset() => custom,
      };

  final String label;

  bool get hasEditableDates => this == singleDay || this == custom;

  const AttendanceExportPeriodType(this.label);
}
