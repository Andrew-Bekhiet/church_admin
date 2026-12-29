import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';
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
  static final DateFormat _wireFormat = DateFormat('yyyy-MM-dd', 'en_US');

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
  String get wire => _wireFormat.format(_utc);

  CoreWeekday get weekday =>
      CoreWeekday.values[_utc.weekday % DateTime.daysPerWeek];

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
    0 => t.notebook.day.today,
    1 => t.notebook.day.yesterday,
    final daysAgo when daysAgo > 1 && daysAgo < DateTime.daysPerWeek =>
      t.notebook.day.onDate(date: weekday.label),
    _ => t.notebook.day.onDate(date: wire.leftToRightDate),
  };
}
