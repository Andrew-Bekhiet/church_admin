import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;

class AutoAttendanceFormController extends AdvancedFormController {
  static const int neverSavedWeekday = 0;
  static const PunchWindow neverSavedWindow = PunchWindow(
    start: TimeOfDay(hour: 0, minute: 0),
    end: TimeOfDay(hour: 0, minute: 0),
  );

  final AutoAttendanceSchedule? savedSchedule;
  final MeetingAudience? _savedAudience;

  late final isEnabled = AdvancedBooleanFieldController<MeetingEditError>(
    initialValue: savedSchedule != null,
  );
  late final weekday = AdvancedFieldController<int?, MeetingEditError>(
    initialValue: savedSchedule?.weekday,
    validator: (weekday) => isEnabled.fieldValue && weekday == null
        ? MeetingEditError.weekdayRequired
        : null,
  );
  late final attendanceWindow =
      AdvancedFieldController<PunchWindowDraft, MeetingEditError>(
        initialValue: PunchWindowDraft.from(savedSchedule?.attendanceWindow),
        validator: (window) =>
            isEnabled.fieldValue ? _errorWithin(window) : null,
      );
  late final recordsCommunion =
      AdvancedBooleanFieldController<MeetingEditError>(
        initialValue: savedSchedule?.communionWindow != null,
      );
  late final communionWindow =
      AdvancedFieldController<PunchWindowDraft, MeetingEditError>(
        initialValue: PunchWindowDraft.from(savedSchedule?.communionWindow),
        validator: _communionWindowError,
      );
  late final recordsServants = AdvancedBooleanFieldController<MeetingEditError>(
    initialValue: savedSchedule?.recordsServants ?? false,
  );

  bool get removesSavedSchedule =>
      savedSchedule != null && !isEnabled.fieldValue;

  bool get _isSavedForServantsAloneWithoutRecordingThem =>
      _savedAudience == MeetingAudience.onlyServants &&
      savedSchedule?.recordsServants == false;

  PunchWindow get draftCommunionWindow =>
      communionWindow.fieldValue.completed ?? neverSavedWindow;

  AutoAttendanceFormController({
    required this.savedSchedule,
    required this._savedAudience,
  }) : super(debugName: 'autoAttendance') {
    registerFields([
      isEnabled,
      weekday,
      attendanceWindow,
      recordsCommunion,
      communionWindow,
      recordsServants,
    ]);
    addRelation(
      attendanceWindow,
      (window) => window,
      (_) => _maybeRecheckCommunionWindow(),
    );
  }

  AutoAttendanceSchedule? toScheduleFor(MeetingAudience audience) =>
      switch ((weekday.fieldValue, attendanceWindow.fieldValue.completed)) {
        (final weekday?, final attendanceWindow?) when isEnabled.fieldValue =>
          AutoAttendanceSchedule(
            weekday: weekday,
            attendanceWindow: attendanceWindow,
            communionWindow: recordsCommunion.fieldValue
                ? communionWindow.fieldValue.completed
                : null,
            recordsServants: recordsServantsAmong(audience),
          ),
        _ => null,
      };

  AutoAttendanceSchedule draftFor(
    MeetingAudience audience,
  ) => AutoAttendanceSchedule(
    weekday: weekday.fieldValue ?? neverSavedWeekday,
    attendanceWindow: attendanceWindow.fieldValue.completed ?? neverSavedWindow,
    communionWindow: recordsCommunion.fieldValue ? draftCommunionWindow : null,
    recordsServants: recordsServantsAmong(audience),
  );

  bool mayLeaveServantsOutOf(MeetingAudience audience) => switch (audience) {
    MeetingAudience.onlyPersons => false,
    MeetingAudience.onlyServants =>
      _isSavedForServantsAloneWithoutRecordingThem,
    MeetingAudience.personsAndServants => true,
  };

  bool recordsServantsAmong(MeetingAudience audience) => switch (audience) {
    MeetingAudience.onlyPersons =>
      _savedAudience == MeetingAudience.onlyPersons &&
          (savedSchedule?.recordsServants ?? false),
    MeetingAudience.onlyServants || MeetingAudience.personsAndServants =>
      !mayLeaveServantsOutOf(audience) || recordsServants.fieldValue,
  };

  MeetingEditError? _communionWindowError(PunchWindowDraft window) {
    if (!isEnabled.fieldValue || !recordsCommunion.fieldValue) return null;

    return _errorWithin(window) ??
        switch ((window.completed, attendanceWindow.fieldValue.completed)) {
          (final communion?, final attendance?)
              when attendance.endsAfterItStarts &&
                  communion.overlaps(attendance) =>
            MeetingEditError.communionOverlapsAttendance,
          _ => null,
        };
  }

  MeetingEditError? _errorWithin(PunchWindowDraft window) =>
      switch (window.completed) {
        null => MeetingEditError.windowTimesRequired,
        PunchWindow(endsAfterItStarts: false) =>
          MeetingEditError.windowEndsBeforeItStarts,
        _ => null,
      };

  void _maybeRecheckCommunionWindow() {
    if (communionWindow.fieldValue.completed == null) return;

    unawaited(communionWindow.validate());
  }
}
