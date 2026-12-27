import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/date_time_extensions.dart';
import 'package:material_ui/material_ui.dart';

enum AttendanceGranularity {
  day,
  week,
  month;

  static const int _longestWeeklyRangeDays = 90;

  static AttendanceGranularity bestForDuration(Duration duration) =>
      switch (duration.inDays) {
        <= DateTime.daysPerWeek => AttendanceGranularity.day,
        <= _longestWeeklyRangeDays => AttendanceGranularity.week,
        _ => AttendanceGranularity.month,
      };

  String get label => switch (this) {
    AttendanceGranularity.day => 'يوم',
    AttendanceGranularity.week => 'أسبوع',
    AttendanceGranularity.month => t.dataAnalysis.calendar.month,
  };

  DateTime bucketStart(DateTime day) => switch (this) {
    AttendanceGranularity.day => day.replaceTimeOfDay(
      const TimeOfDay(hour: 0, minute: 0),
    ),
    AttendanceGranularity.week =>
      day
          .subtract(
            Duration(days: day.weekday % DateTime.daysPerWeek),
          )
          .replaceTimeOfDay(
            const TimeOfDay(hour: 0, minute: 0),
          ),
    AttendanceGranularity.month => DateTime(day.year, day.month),
  };
}
