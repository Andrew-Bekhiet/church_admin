import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

export 'package:material_ui/material_ui.dart' show TimeOfDay;

TimeOfDay timeFromString(dynamic data) {
  final [hour, minute, ...] = (data as String).split(':');

  return TimeOfDay(hour: int.parse(hour), minute: int.parse(minute));
}

String timeToString(TimeOfDay time) => DateFormat.Hms(
  'en_US',
).format(DateTime.utc(2024, 1, 1, time.hour, time.minute));
