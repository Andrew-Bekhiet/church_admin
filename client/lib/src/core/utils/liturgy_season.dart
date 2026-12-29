import 'package:clock/clock.dart';

enum LiturgySeason {
  christmas,
  holyWeek,
  pentecost;

  static const _julianLeapCycleYears = 4;
  static const _metonicCycleYears = 19;
  static const _epactDaysInLunarMonth = 30;
  static const _julianPaschalEpactOffset = 15;
  static const _leapCycleWeekdayWeight = 2;
  static const _weekCycleWeekdayWeight = 4;
  static const _julianPaschalWeekdayOffset = 34;

  static LiturgySeason? get current {
    final now = clock.now();

    final epiphany = DateTime(now.year, 1, 19);
    final christmasSeasonStart = DateTime(now.year, 12, 25);

    if (now.isBefore(epiphany) || now.isAfter(christmasSeasonStart)) {
      return LiturgySeason.christmas;
    }

    final resurrectionDay = getRessurectionDate(now.year);
    final palmSundayEnd = resurrectionDay
        .subtract(const Duration(days: 7))
        .add(const Duration(hours: 15));
    final holyWeekeEnd = resurrectionDay.subtract(
      const Duration(days: 1, hours: 3),
    );
    final pentecostEnd = resurrectionDay.add(const Duration(days: 50));

    if (now.isBetween(palmSundayEnd, holyWeekeEnd)) {
      return LiturgySeason.holyWeek;
    } else if (now.isBetween(
      holyWeekeEnd,
      pentecostEnd,
    )) {
      return LiturgySeason.pentecost;
    }

    return null;
  }
}

DateTime getRessurectionDate([int? year]) {
  year ??= DateTime.now().year;
  final int a = year % LiturgySeason._julianLeapCycleYears;
  final int b = year % DateTime.daysPerWeek;
  final int c = year % LiturgySeason._metonicCycleYears;
  final int d =
      (LiturgySeason._metonicCycleYears * c +
          LiturgySeason._julianPaschalEpactOffset) %
      LiturgySeason._epactDaysInLunarMonth;
  final int e =
      (LiturgySeason._leapCycleWeekdayWeight * a +
          LiturgySeason._weekCycleWeekdayWeight * b -
          d +
          LiturgySeason._julianPaschalWeekdayOffset) %
      DateTime.daysPerWeek;

  return DateTime(year, (d + e + 114) ~/ 31, ((d + e + 114) % 31) + 14);
}

extension DateBetween on DateTime {
  bool isBetween(DateTime start, DateTime end) {
    return isAfter(start) && isBefore(end);
  }
}
