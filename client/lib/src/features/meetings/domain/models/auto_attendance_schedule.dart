import 'package:church_admin/src/features/meetings/domain/models/punch_window.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class AutoAttendanceSchedule extends Equatable {
  static final DateTime _lastDayBeforeAnIsoWeek = DateTime.utc(2023, 12, 31);

  final int weekday;
  final PunchWindow attendanceWindow;
  final PunchWindow? communionWindow;
  final bool recordsServants;

  String get weekdayName => DateFormat.EEEE(
    'ar',
  ).format(_lastDayBeforeAnIsoWeek.add(Duration(days: weekday)));

  @override
  List<Object?> get props => [
    weekday,
    attendanceWindow,
    communionWindow,
    recordsServants,
  ];

  const AutoAttendanceSchedule({
    required this.weekday,
    required this.attendanceWindow,
    required this.recordsServants,
    this.communionWindow,
  });
}
