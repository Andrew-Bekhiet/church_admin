import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_save_outcome.dart';
import 'package:church_admin/src/features/meetings/domain/models/auto_attendance_schedule.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/punch_window.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const meeting = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
  );
  const formOpenDuration = Duration(seconds: 12, milliseconds: 345);
  const schedule = AutoAttendanceSchedule(
    weekday: DateTime.friday,
    attendanceWindow: PunchWindow(
      start: TimeOfDay(hour: 9, minute: 0),
      end: TimeOfDay(hour: 11, minute: 0),
    ),
    recordsServants: true,
  );
  final onSaturday = schedule.copyWith(weekday: DateTime.saturday);

  for (final (saved, chosen, change) in [
    (null, null, 'unchanged'),
    (null, schedule, 'turnedOn'),
    (schedule, null, 'turnedOff'),
    (schedule, onSaturday, 'edited'),
    (schedule, schedule, 'unchanged'),
  ]) {
    test('a save from $saved to $chosen sends its schedule as $change', () {
      final event = MeetingSaveAttempt(
        savedSchedule: saved,
        chosenSchedule: chosen,
        entity: meeting,
        isCreate: false,
        formOpenDuration: formOpenDuration,
        outcome: const InvalidObject<Meeting>(),
      );

      expect(event.name, 'data_entry:object_save_attempt');
      expect(event.properties, {
        'entity_type': 'meeting',
        'meeting_id': meeting.id,
        'is_create': false,
        'outcome': 'invalid',
        'form_open_duration_seconds': formOpenDuration.inSeconds,
        'auto_attendance_change': change,
        'has_auto_attendance': chosen != null,
        if (chosen != null) ...{
          'auto_attendance_records_servants': true,
          'auto_attendance_records_communion': false,
        },
      });
    });
  }
}
