import 'dart:async';

import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/features/meetings/domain/models/auto_attendance_schedule.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_error.dart';
import 'package:church_admin/src/features/meetings/domain/models/punch_window.dart';
import 'package:church_admin/src/features/meetings/domain/models/punch_window_draft.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;

class AutoAttendanceFormController extends AdvancedFormController {
  static const int neverSavedWeekday = 0;
  static const PunchWindow neverSavedWindow = PunchWindow(
    start: TimeOfDay(hour: 0, minute: 0),
    end: TimeOfDay(hour: 0, minute: 0),
  );

  final AutoAttendanceSchedule? savedSchedule;
  final MeetingAudience? _savedAudience;

  late final weekday = AdvancedFieldController<int?, MeetingEditError>(
    initialValue: savedSchedule?.weekday,
    validator: (weekday) =>
        weekday == null ? MeetingEditError.weekdayRequired : null,
  );
  late final attendanceWindow =
      AdvancedFieldController<PunchWindowDraft, MeetingEditError>(
        initialValue: PunchWindowDraft.from(savedSchedule?.attendanceWindow),
        validator: _errorWithin,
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

  bool get _isSavedForServantsAloneWithoutRecordingThem =>
      _savedAudience == MeetingAudience.onlyServants &&
      savedSchedule?.recordsServants == false;

  PunchWindow get draftCommunionWindow =>
      communionWindow.fieldValue.completed ?? neverSavedWindow;

  bool get _isComplete =>
      weekday.fieldValue != null &&
      attendanceWindow.fieldValue.completed != null &&
      (!recordsCommunion.fieldValue ||
          communionWindow.fieldValue.completed != null);

  AutoAttendanceFormController({
    required this.savedSchedule,
    required this._savedAudience,
  }) : super(debugName: 'autoAttendance') {
    registerFields([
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

  AutoAttendanceSchedule? toScheduleIfCompleteFor(MeetingAudience audience) =>
      _isComplete ? draftFor(audience) : null;

  AutoAttendanceSchedule draftFor(
    MeetingAudience audience,
  ) => AutoAttendanceSchedule(
    weekday: weekday.fieldValue ?? neverSavedWeekday,
    attendanceWindow: attendanceWindow.fieldValue.completed ?? neverSavedWindow,
    communionWindow: recordsCommunion.fieldValue ? draftCommunionWindow : null,
    recordsServants: recordsServantsAmong(audience),
  );

  bool hasChoiceToRecordServantsAmong(MeetingAudience audience) =>
      switch (audience) {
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
      !hasChoiceToRecordServantsAmong(audience) || recordsServants.fieldValue,
  };

  MeetingEditError? _communionWindowError(PunchWindowDraft window) {
    if (!recordsCommunion.fieldValue) return null;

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
          MeetingEditError.windowMustEndAfterItStarts,
        _ => null,
      };

  void _maybeRecheckCommunionWindow() {
    if (communionWindow.fieldValue.completed == null) return;

    unawaited(communionWindow.validate());
  }
}
