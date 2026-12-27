import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// A calendar day in Africa/Cairo: what the Core calls a "day" everywhere,
/// whatever the phone's time zone. The phone's own date is wrong for this
/// near midnight or on a phone set to another time zone, and the Core then
/// refuses the day.
class CairoDay extends Equatable {
  static tz.Location get _cairo {
    if (!_zonesLoaded) {
      tz_data.initializeTimeZones();
      _zonesLoaded = true;
    }

    return tz.getLocation(_cairoZone);
  }

  static const _cairoZone = 'Africa/Cairo';
  static const _daysPerWeek = 7;
  static const _yearDigits = 4;

  static bool _zonesLoaded = false;

  /// Reads the Core's `YYYY-MM-DD`; null when [raw] is not one.
  static CairoDay? tryParseWire(String? raw) {
    if (raw == null) return null;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return null;

    return CairoDay(year: parsed.year, month: parsed.month, day: parsed.day);
  }

  final int year;
  final int month;
  final int day;

  /// The day as the Core sends and takes it: `YYYY-MM-DD`.
  String get wire =>
      '${year.toString().padLeft(_yearDigits, '0')}-'
      '${month.toString().padLeft(MonthDayKey.fieldWidth, '0')}-'
      '${day.toString().padLeft(MonthDayKey.fieldWidth, '0')}';

  CoreWeekday get weekday => CoreWeekday.values[_utc.weekday % _daysPerWeek];

  @override
  List<Object?> get props => [year, month, day];

  DateTime get _utc => DateTime.utc(year, month, day);

  const CairoDay({required this.year, required this.month, required this.day});

  /// Today in Cairo, by [clock].
  factory CairoDay.today() => CairoDay.of(clock.now());

  /// The Cairo day [instant] falls on.
  factory CairoDay.of(DateTime instant) {
    final cairo = tz.TZDateTime.from(instant, _cairo);

    return CairoDay(year: cairo.year, month: cairo.month, day: cairo.day);
  }

  /// The day [days] later (earlier when negative).
  CairoDay plusDays(int days) {
    final shifted = DateTime.utc(year, month, day + days);

    return CairoDay(year: shifted.year, month: shifted.month, day: shifted.day);
  }

  /// How many days [earlier] is before this one (negative when after).
  int daysSince(CairoDay earlier) => _utc.difference(earlier._utc).inDays;

  /// What the notebook calls this day seen from [today]: «النهارده»,
  /// «امبارح», the weekday («يوم الخميس») within the past week, else the
  /// date.
  String nameFrom(CairoDay today) => switch (today.daysSince(this)) {
    0 => 'النهارده',
    1 => 'امبارح',
    final daysAgo when daysAgo > 1 && daysAgo < _daysPerWeek =>
      'يوم ${weekday.label}',
    _ => 'يوم ${wire.leftToRightDate}',
  };
}
