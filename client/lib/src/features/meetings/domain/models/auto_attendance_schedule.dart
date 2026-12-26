import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

typedef PunchRecording = ({
  bool ofServants,
  bool ofCommunion,
  int weekday,
  PunchWindow window,
});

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

  Set<PunchRecording> recordingsAmong(MeetingAudience audience) => {
    for (final ofServants in [
      if (audience.includesPersons) false,
      if (audience.includesServants) true,
    ]) ...{
      if (!ofServants || recordsServants)
        (
          ofServants: ofServants,
          ofCommunion: false,
          weekday: weekday,
          window: attendanceWindow,
        ),
      if (communionWindow case final communionWindow?)
        (
          ofServants: ofServants,
          ofCommunion: true,
          weekday: weekday,
          window: communionWindow,
        ),
    },
  };
}
