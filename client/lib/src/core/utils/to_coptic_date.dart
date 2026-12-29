// Derived from NodaTime (Apache 2.0 License)
// https://github.com/nodatime/nodatime

import 'package:material_ui/material_ui.dart';

extension ToCopticDate on DateTime {
  static const daysInCopticMonth = 30;
  static const _meanJulianYearDays = 365.25;
  static const _daysInCommonYear = 365;
  static const _epagomenalMonth = 13;
  static const _epagomenalDaysInLeapYear = 6;
  static const _epagomenalDaysInCommonYear = 5;
  static const _yearInLeapCycleMask = 3;
  static const _leapYearInCycle = 3;
  static const _leapCycleYearsLog2 = 2;
  static const _copticYearOfUnixEpoch = 1687;
  static const _copticNewYearOffsetDays = 112;

  static bool _isLeapYear(int year) {
    return (year & _yearInLeapCycleMask) == _leapYearInCycle;
  }

  static int _calculateStartOfYearDays(int year) {
    // Calculate days relative to 1687 Coptic (aligned with Unix epoch)
    final relativeYear = year - _copticYearOfUnixEpoch;
    int leapYears;

    if (relativeYear <= 0) {
      leapYears = (relativeYear + _yearInLeapCycleMask) >> _leapCycleYearsLog2;
    } else {
      leapYears = relativeYear >> _leapCycleYearsLog2;
      if (!_isLeapYear(year)) {
        leapYears++;
      }
    }

    final ret = relativeYear * _daysInCommonYear + leapYears;

    return ret + (_daysInCommonYear - _copticNewYearOffsetDays); // Adjust for difference between 1687-01-01 and 1686-04-23
  }

  ({int year, int month, int day}) toCopticDate() {
    final DateTime gregorianDate = DateUtils.dateOnly(this);
    // Constants
    const copticEpochOffset =
        -615558; // Days between Coptic epoch and Unix epoch

    // Convert Gregorian date to days since Unix epoch
    final unixEpoch = DateTime(1970);
    final daysSinceEpoch =
        ((gregorianDate.millisecondsSinceEpoch -
                    unixEpoch.millisecondsSinceEpoch) /
                Duration.millisecondsPerDay)
            .round();

    // Convert to Coptic calendar
    // First get the year
    final approximateYear =
        ((daysSinceEpoch - copticEpochOffset) / _meanJulianYearDays).floor() +
        1;

    // Find the exact year
    var year = approximateYear;
    var startOfYear = _calculateStartOfYearDays(year);
    while (startOfYear > daysSinceEpoch) {
      year--;
      startOfYear = _calculateStartOfYearDays(year);
    }

    // Calculate day of year
    final dayOfYear = daysSinceEpoch - startOfYear + 1;

    // Convert to month and day
    final month = (dayOfYear / daysInCopticMonth).ceil();
    final day = ((dayOfYear - 1) % daysInCopticMonth) + 1;

    // Handle the last month special case
    if (month == _epagomenalMonth) {
      final maxDay = _isLeapYear(year)
          ? _epagomenalDaysInLeapYear
          : _epagomenalDaysInCommonYear;
      if (day > maxDay) {
        return (
          year: year + 1,
          month: 1,
          day: day - maxDay,
        );
      }
    }

    return (year: year, month: month, day: day);
  }
}
