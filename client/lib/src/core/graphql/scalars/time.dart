import 'package:material_ui/material_ui.dart';

export 'package:material_ui/material_ui.dart' show TimeOfDay;

TimeOfDay timeFromString(dynamic data) {
  final [hour, minute, ...] = (data as String).split(':');

  return TimeOfDay(hour: int.parse(hour), minute: int.parse(minute));
}

String timeToString(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}:00';
