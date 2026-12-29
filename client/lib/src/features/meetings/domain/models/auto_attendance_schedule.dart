import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/punch_recording.dart';
import 'package:church_admin/src/features/meetings/domain/models/punch_window.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class AutoAttendanceSchedule extends Equatable {
  static const List<int> weekdaysFromSunday = [
    DateTime.sunday,
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.saturday,
  ];

  static final DateTime _lastDayBeforeAnIsoWeek = DateTime.utc(2023, 12, 31);

  static String nameOfWeekday(int weekday) => DateFormat.EEEE(
    'ar',
  ).format(_lastDayBeforeAnIsoWeek.add(Duration(days: weekday)));

  final int weekday;
  final PunchWindow attendanceWindow;
  final PunchWindow? communionWindow;
  final bool recordsServants;

  String get weekdayName => nameOfWeekday(weekday);

  AutoAttendanceSchedule get withoutCommunion => AutoAttendanceSchedule(
    weekday: weekday,
    attendanceWindow: attendanceWindow,
    recordsServants: recordsServants,
  );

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

  AutoAttendanceSchedule copyWith({
    int? weekday,
    PunchWindow? attendanceWindow,
    PunchWindow? communionWindow,
    bool? recordsServants,
  }) => AutoAttendanceSchedule(
    weekday: weekday ?? this.weekday,
    attendanceWindow: attendanceWindow ?? this.attendanceWindow,
    communionWindow: communionWindow ?? this.communionWindow,
    recordsServants: recordsServants ?? this.recordsServants,
  );

  Set<PunchRecording> buildPunchRecordingsForAudience(
    MeetingAudience audience,
  ) => {
    for (final ofServants in [
      if (audience.includesPersons) false,
      if (audience.includesServants) true,
    ]) ...{
      if (!ofServants || recordsServants)
        PunchRecording(
          ofServants: ofServants,
          ofCommunion: false,
          weekday: weekday,
          window: attendanceWindow,
        ),
      if (communionWindow case final communionWindow?)
        PunchRecording(
          ofServants: ofServants,
          ofCommunion: true,
          weekday: weekday,
          window: communionWindow,
        ),
    },
  };
}
