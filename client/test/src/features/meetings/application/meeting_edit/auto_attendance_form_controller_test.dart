import 'package:church_admin/church_admin.dart';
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

  AutoAttendanceFormController enabledForm({
    PunchWindowDraft attendance = const PunchWindowDraft(
      start: nine,
      end: eleven,
    ),
  }) => formOf()
    ..isEnabled.setValue(true)
    ..weekday.setValue(DateTime.friday)
    ..attendanceWindow.setValue(attendance);

  test('a saved schedule nobody edited is kept as it is', () {
    expect(formOf(fridayMorning).toScheduleFor(everyone), fridayMorning);
  });

  test('turning automatic attendance off drops the schedule', () async {
    final form = formOf(fridayMorning)..isEnabled.setValue(false);

    expect(await form.validate(), isTrue);
    expect(form.toScheduleFor(everyone), isNull);
    expect(form.removesSavedSchedule, isTrue);
  });

  test('turning it back on brings the schedule back', () {
    final form = formOf(fridayMorning)
      ..isEnabled.setValue(false)
      ..isEnabled.setValue(true);

    expect(form.toScheduleFor(everyone), fridayMorning);
  });

  test('turning communion off drops its window only', () {
    final form = formOf(fridayMorning)..recordsCommunion.setValue(false);

    expect(
      form.toScheduleFor(everyone),
      const AutoAttendanceSchedule(
        weekday: DateTime.friday,
        attendanceWindow: PunchWindow(start: nine, end: eleven),
        recordsServants: true,
      ),
    );
  });

  test('an automatic schedule needs a weekday and both times', () async {
    final form = formOf()..isEnabled.setValue(true);

    expect(await form.validate(), isFalse);
    expect(
      (form.weekday.value.error, form.attendanceWindow.value.error),
      (
        MeetingEditError.weekdayRequired,
        MeetingEditError.windowTimesRequired,
      ),
    );
  });

  test('a meeting without automatic attendance needs neither', () async {
    expect(await formOf().validate(), isTrue);
  });

  for (final (description, end) in const [
    ('before it starts', seven),
    ('when it starts', nine),
  ]) {
    test('a window may not end $description', () async {
      final form = enabledForm(
        attendance: PunchWindowDraft(start: nine, end: end),
      );

      expect(await form.validate(), isFalse);
      expect(
        form.attendanceWindow.value.error,
        MeetingEditError.windowEndsBeforeItStarts,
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
      final form = enabledForm()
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
      final form = enabledForm()..recordsServants.setValue(chosen);

      expect(form.toScheduleFor(audience)?.recordsServants, saved);
    });
  }
}
