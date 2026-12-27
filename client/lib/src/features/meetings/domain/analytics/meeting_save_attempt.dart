part of 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';

final class MeetingSaveAttempt extends PlainObjectSaveAttempt {
  final AutoAttendanceSchedule? savedSchedule;
  final AutoAttendanceSchedule? chosenSchedule;
  final bool losesAutoAttendanceForGood;

  @override
  Json get properties => {
    ...super.properties,
    'auto_attendance_change': switch ((savedSchedule, chosenSchedule)) {
      (null, null) => 'unchanged',
      (null, _) => 'turnedOn',
      (_, null) => 'turnedOff',
      (final saved, final chosen) => saved == chosen ? 'unchanged' : 'edited',
    },
    'has_auto_attendance': chosenSchedule != null,
    if (chosenSchedule case final schedule?) ...{
      'auto_attendance_records_servants': schedule.recordsServants,
      'auto_attendance_records_communion': schedule.communionWindow != null,
    },
    'loses_auto_attendance_for_good': losesAutoAttendanceForGood,
  };

  MeetingSaveAttempt({
    required this.savedSchedule,
    required this.chosenSchedule,
    required this.losesAutoAttendanceForGood,
    required super.entity,
    required super.isCreate,
    required super.formOpenDuration,
    required super.outcome,
  });
}
