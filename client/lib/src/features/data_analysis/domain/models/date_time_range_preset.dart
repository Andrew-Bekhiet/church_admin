import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

sealed class DateTimeRangePreset with Equatable {
  String get label;

  Duration get duration;

  DateTimeRange get range;

  @override
  List<Object?> get props => [range];
}

sealed class _PastDateTimeRangePreset extends DateTimeRangePreset {
  final DateTime today = DateUtils.dateOnly(clock.now());

  @override
  DateTimeRange get range => DateTimeRange(
    start: DateUtils.addDaysToDate(today, -duration.inDays),
    end: today,
  );
}

final class TodayDateTimeRangePreset extends DateTimeRangePreset {
  final DateTime today = DateUtils.dateOnly(clock.now());

  @override
  String get label => 'اليوم';

  @override
  Duration get duration => const Duration(days: 1);

  /// Range bounds are consumed inclusively (`_gte`/`_lte`), so today's data is
  /// the degenerate range [today, today].
  @override
  DateTimeRange get range => DateTimeRange(start: today, end: today);
}

final class SingleDayDateTimeRangePreset extends DateTimeRangePreset {
  final DateTime day;

  @override
  String get label => 'يوم واحد';

  @override
  Duration get duration => const Duration(days: 1);

  @override
  DateTimeRange get range => DateTimeRange(start: day, end: day);

  SingleDayDateTimeRangePreset({required DateTime day})
    : day = DateUtils.dateOnly(day);
}

final class PastMonthDateTimeRangePreset extends _PastDateTimeRangePreset {
  @override
  String get label => 'الشهر الماضي';

  @override
  Duration get duration => const Duration(days: 30);
}

final class PastQuarterDateTimeRangePreset extends _PastDateTimeRangePreset {
  @override
  String get label => 'الـ٣ شهور الماضية';

  @override
  Duration get duration => const Duration(days: 90);
}

final class PastYearDateTimeRangePreset extends _PastDateTimeRangePreset {
  @override
  String get label => 'العام الماضي';

  @override
  Duration get duration => const Duration(days: 365);
}

final class CustomDateTimeRangePreset extends DateTimeRangePreset {
  @override
  final DateTimeRange range;

  @override
  String get label => 'فترة مخصصة';

  @override
  Duration get duration => range.duration;

  CustomDateTimeRangePreset({required this.range});
}
