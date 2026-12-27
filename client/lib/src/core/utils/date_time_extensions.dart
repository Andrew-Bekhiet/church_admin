import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_spelling.dart';
import 'package:clock/clock.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart';

extension DateTimeExtensions on DateTime {
  String toDurationString({bool appendSince = true, DateTime? now}) {
    if (appendSince) {
      return format(this, locale: 'ar', clock: now ?? clock.now());
    }

    return format(
      this,
      locale: 'ar',
      clock: now ?? clock.now(),
    ).replaceAll(ArabicSpelling.timeagoPrefix, '');
  }

  String toArabicElapsedTimeOrNowIfUnderAMinute({DateTime? now}) {
    final currentTime = now ?? clock.now();
    if (currentTime.difference(this) < const Duration(minutes: 1)) {
      return t.core.elapsedTime.now;
    }

    return toDurationString(now: currentTime);
  }

  String toLocalArabicWeekdayDateAndTime() =>
      DateFormat.yMEd('ar').add_jm().format(toLocal());

  int calendarDaysUntil(DateTime other) {
    return DateTime.utc(
      other.year,
      other.month,
      other.day,
    ).difference(DateTime.utc(year, month, day)).inDays;
  }

  DateTime truncateToDay() {
    return DateTime(year, month, day);
  }

  DateTime replaceTimeOfDay(TimeOfDay time) {
    return DateTime(
      year,
      month,
      day,
      time.hour,
      time.minute,
      second,
      millisecond,
      microsecond,
    );
  }

  DateTime replaceTime(DateTime time) {
    return DateTime(
      year,
      month,
      day,
      time.hour,
      time.minute,
      time.second,
      time.millisecond,
      time.microsecond,
    );
  }

  DateTime replaceDate(DateTime date) {
    return DateTime(
      date.year,
      date.month,
      date.day,
      hour,
      minute,
      second,
      millisecond,
      microsecond,
    );
  }
}

extension DateTimeRangeExtensions on DateTimeRange {
  int get inclusiveCalendarDays => start.calendarDaysUntil(end) + 1;
}
