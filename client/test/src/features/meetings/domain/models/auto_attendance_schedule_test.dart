import 'package:church_admin/src/features/meetings/domain/models/auto_attendance_schedule.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/punch_window.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const nine = TimeOfDay(hour: 9, minute: 0);
  const eleven = TimeOfDay(hour: 11, minute: 30);

  group('the schedule of a meeting read from the server', () {
    const unscheduled = {'id': 'meeting-1', 'name': 'مدارس الأحد'};
    const fridayMorning = {
      ...unscheduled,
      'autoAttendanceWeekday': DateTime.friday,
      'autoAttendanceStartTime': '09:00:00',
      'autoAttendanceEndTime': '11:30:00',
    };

    test('is absent when automatic attendance is off', () {
      expect(Meeting.fromJson(unscheduled).autoAttendanceSchedule, isNull);
    });

    test('holds the weekday and the attendance window', () {
      expect(
        Meeting.fromJson(fridayMorning).autoAttendanceSchedule,
        const AutoAttendanceSchedule(
          weekday: DateTime.friday,
          attendanceWindow: PunchWindow(start: nine, end: eleven),
          recordsServants: false,
        ),
      );
    });

    test('holds the communion window and the servants setting when set', () {
      final schedule = Meeting.fromJson(const {
        ...fridayMorning,
        'autoCommunionStartTime': '07:00:00',
        'autoCommunionEndTime': '09:00:00',
        'autoAttendanceRecordsServants': true,
      }).autoAttendanceSchedule;

      expect(
        (schedule?.communionWindow, schedule?.recordsServants),
        (
          const PunchWindow(
            start: TimeOfDay(hour: 7, minute: 0),
            end: nine,
          ),
          true,
        ),
      );
    });
  });

  group('the weekday of a schedule is named in Arabic', () {
    setUpAll(() => initializeDateFormatting('ar'));

    for (final (weekday, name) in const [
      (DateTime.monday, 'الاثنين'),
      (DateTime.friday, 'الجمعة'),
      (DateTime.sunday, 'الأحد'),
    ]) {
      test(name, () {
        expect(
          AutoAttendanceSchedule(
            weekday: weekday,
            attendanceWindow: const PunchWindow(start: nine, end: eleven),
            recordsServants: false,
          ).weekdayName,
          name,
        );
      });
    }
  });
}
