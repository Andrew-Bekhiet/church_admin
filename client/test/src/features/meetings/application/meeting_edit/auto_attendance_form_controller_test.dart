import 'package:church_admin/src/features/meetings/application/meeting_edit/auto_attendance_form_controller.dart';
import 'package:church_admin/src/features/meetings/domain/models/auto_attendance_schedule.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_error.dart';
import 'package:church_admin/src/features/meetings/domain/models/punch_window.dart';
import 'package:church_admin/src/features/meetings/domain/models/punch_window_draft.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const seven = TimeOfDay(hour: 7, minute: 0);
  const nine = TimeOfDay(hour: 9, minute: 0);
  const ten = TimeOfDay(hour: 10, minute: 0);
  const eleven = TimeOfDay(hour: 11, minute: 0);
  const everyone = MeetingAudience.personsAndServants;
  const fridayMorning = AutoAttendanceSchedule(
    weekday: DateTime.friday,
    attendanceWindow: PunchWindow(start: nine, end: eleven),
    communionWindow: PunchWindow(start: seven, end: nine),
    recordsServants: true,
  );

  AutoAttendanceFormController formOf([AutoAttendanceSchedule? saved]) {
    final form = AutoAttendanceFormController(
      savedSchedule: saved,
      savedAudience: saved == null ? null : everyone,
    );
    addTearDown(form.dispose);

    return form;
  }

  AutoAttendanceFormController filledForm({
    PunchWindowDraft attendance = const PunchWindowDraft(
      start: nine,
      end: eleven,
    ),
  }) => formOf()
    ..weekday.setValue(DateTime.friday)
    ..attendanceWindow.setValue(attendance);

  test('a saved schedule nobody edited is kept as it is', () {
    expect(
      formOf(fridayMorning).toScheduleIfCompleteFor(everyone),
      fridayMorning,
    );
  });

  test('turning communion off drops its window only', () {
    final form = formOf(fridayMorning)..recordsCommunion.setValue(false);

    expect(
      form.toScheduleIfCompleteFor(everyone),
      const AutoAttendanceSchedule(
        weekday: DateTime.friday,
        attendanceWindow: PunchWindow(start: nine, end: eleven),
        recordsServants: true,
      ),
    );
  });

  test('an automatic schedule needs a weekday and both times', () async {
    final form = formOf();

    expect(await form.validate(), isFalse);
    expect(
      (form.weekday.value.error, form.attendanceWindow.value.error),
      (
        MeetingEditError.weekdayRequired,
        MeetingEditError.windowTimesRequired,
      ),
    );
  });

  for (final (description, end) in const [
    ('before it starts', seven),
    ('when it starts', nine),
  ]) {
    test('a window may not end $description', () async {
      final form = filledForm(
        attendance: PunchWindowDraft(start: nine, end: end),
      );

      expect(await form.validate(), isFalse);
      expect(
        form.attendanceWindow.value.error,
        MeetingEditError.windowMustEndAfterItStarts,
      );
    });
  }

  for (final (description, communion, error) in const [
    ('running into attendance', PunchWindowDraft(start: seven, end: ten), true),
    ('within attendance', PunchWindowDraft(start: ten, end: eleven), true),
    (
      'ending when attendance starts',
      PunchWindowDraft(start: seven, end: nine),
      false,
    ),
    (
      'starting when attendance ends',
      PunchWindowDraft(start: eleven, end: TimeOfDay(hour: 12, minute: 0)),
      false,
    ),
  ]) {
    test('a communion window $description is '
        '${error ? 'rejected' : 'accepted'}', () async {
      final form = filledForm()
        ..recordsCommunion.setValue(true)
        ..communionWindow.setValue(communion);

      expect(await form.validate(), !error);
      expect(
        form.communionWindow.value.error,
        error ? MeetingEditError.communionOverlapsAttendance : null,
      );
    });
  }

  test('moving the attendance window onto the saved communion window is '
      'reported at once', () {
    final form = formOf(fridayMorning);

    form.attendanceWindow.setValue(
      const PunchWindowDraft(start: seven, end: eleven),
    );

    expect(
      form.communionWindow.value.error,
      MeetingEditError.communionOverlapsAttendance,
    );
  });

  for (final (audience, chosen, saved) in const [
    (MeetingAudience.personsAndServants, true, true),
    (MeetingAudience.personsAndServants, false, false),
    (MeetingAudience.onlyPersons, true, false),
    (MeetingAudience.onlyServants, false, true),
  ]) {
    test('with the servants switch ${chosen ? 'on' : 'off'}, a meeting for '
        '${audience.name} ${saved ? 'records' : 'does not record'} servants '
        'from fingerprints', () {
      final form = filledForm()..recordsServants.setValue(chosen);

      expect(form.toScheduleIfCompleteFor(audience)?.recordsServants, saved);
    });
  }
}
