import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/attendance/application/attendance_presence_filter.dart';
import 'package:church_admin/src/features/attendance/application/attendance_save_tracking.dart';
import 'package:church_admin/src/features/attendance/application/attendance_sorting.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undo_presenter.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/application/undo_tracking_attendance_presenter.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_mark_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_recording_mode.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_settings.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_time_edit_outcome.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';

class RecordAttendanceAnalytics {
  static Iterable<AttendanceAnalyticsEvent> _rosterChangesBetween(
    RecordAttendanceLoaded previous,
    RecordAttendanceLoaded next,
  ) sync* {
    final meeting = next.meeting;
    if (meeting.id != previous.meeting.id) {
      yield AttendanceMeetingSwitch(
        meeting,
        fromMeetingId: previous.meeting.id,
      );

      return;
    }

    if (next.grouping != previous.grouping) {
      yield AttendanceGroupingToggle(meeting, next.grouping);
    }
    if (next.sort != previous.sort) {
      yield _sortChangeBetween(meeting, previous.sort, next.sort);
    }
    if (next.streakWindowDays != previous.streakWindowDays) {
      yield AttendanceStreakWindowChange(meeting, next.streakWindowDays);
    }
    if (next.searchQuery case final query?
        when query.isNotEmpty && query != previous.searchQuery) {
      yield AttendanceSearchRun(
        meeting,
        query: query,
        resultCount: next.entries.length,
      );
    }
  }

  static AttendanceSortingAnalyticsEvent _sortChangeBetween(
    Meeting meeting,
    AttendanceSorting previous,
    AttendanceSorting next,
  ) =>
      AttendanceSortingAnalyticsEvent.sortTypeOf(previous) ==
          AttendanceSortingAnalyticsEvent.sortTypeOf(next)
      ? AttendanceSortReverse(meeting, next)
      : AttendanceSortChange(meeting, next);

  final AnalyticsService _analyticsService;

  (String meetingId, DateTime day)? _currentRoster;
  AttendanceRecordingMode? _trackedViewOnlyReason;

  RecordAttendanceAnalytics(this._analyticsService);

  void track(AttendanceAnalyticsEvent event) => _analyticsService.track(event);

  void maybeTrackRosterChange(
    RecordAttendanceState previous,
    RecordAttendanceLoaded next,
  ) {
    if (previous is RecordAttendanceLoaded) {
      _rosterChangesBetween(previous, next).forEach(track);
    }
    _maybeTrackViewOnlyShow(next);
  }

  void _maybeTrackViewOnlyShow(RecordAttendanceLoaded roster) {
    final RecordAttendanceLoaded(:meeting, :selectedDate, :mode) = roster;
    final rosterIdentity = (meeting.id, selectedDate);
    if (rosterIdentity != _currentRoster) {
      _currentRoster = rosterIdentity;
      _trackedViewOnlyReason = null;
    }

    if (roster.rosterStatus != RosterStatus.ready ||
        mode.canRecordAttendance ||
        mode == _trackedViewOnlyReason) {
      return;
    }

    _trackedViewOnlyReason = mode;
    track(AttendanceViewOnlyShow(meeting, reason: mode, day: selectedDate));
  }

  void trackOldDayEditing(
    Meeting meeting, {
    required bool isOn,
    required DateTime day,
  }) => track(AttendanceOldDayEditingToggle(meeting, isOn: isOn, day: day));

  void maybeTrackDateChange(RecordAttendanceState roster, DateTime day) {
    if (roster is! RecordAttendanceLoaded) return;

    track(
      AttendanceDateChange(
        roster.meeting,
        day: day,
        hasRecordsOnDay: roster.recordedDays.contains(day),
      ),
    );
  }

  void maybeTrackPresenceFilterChange(
    RecordAttendanceState roster,
    AttendancePresenceFilter presenceFilter, {
    required bool isReset,
  }) {
    if (roster is! RecordAttendanceLoaded) return;

    track(
      AttendancePresenceFilterChange(
        roster.meeting,
        presenceFilter: presenceFilter,
        isReset: isReset,
        presentCount: roster.presentCount,
        eligibleCount: roster.eligibleCount,
      ),
    );
  }

  AttendanceUndoPresenter withUndoTracking(
    AttendanceUndoPresenter presenter,
    Meeting meeting,
    MeetingRosterEntry entry,
  ) => UndoTrackingAttendancePresenter(
    presenter,
    (undoneChange) => track(
      AttendanceUndo(
        meeting,
        personId: entry.person.id,
        undoneChange: undoneChange,
      ),
    ),
  );

  AttendanceSaveTracking markTracking(
    RecordAttendanceState rosterAtMark,
    MeetingRosterEntry entry,
    bool isMarkedPresent,
  ) {
    if (rosterAtMark is! RecordAttendanceLoaded) {
      return const UntrackedAttendanceSave();
    }

    final rosterSettings = AttendanceRosterSettings.of(rosterAtMark);
    final newState = isMarkedPresent
        ? AttendanceMarkState.present
        : AttendanceMarkState.absent;

    return TrackedAttendanceSave(
      ({required isSaved}) => track(
        AttendancePersonMark(
          rosterAtMark.meeting,
          personId: entry.person.id,
          newState: newState,
          rosterSettings: rosterSettings,
          isSuccess: isSaved,
        ),
      ),
    );
  }

  void trackRejectedTimeEdit(
    Meeting meeting,
    AttendanceRecord editedRecord,
  ) => track(
    AttendanceTimeEdit(
      meeting,
      personId: editedRecord.personId,
      outcome: AttendanceTimeEditOutcome.rejectedAsFuture,
    ),
  );

  AttendanceSaveTracking timeEditTracking(
    Meeting meeting,
    AttendanceRecord editedRecord,
  ) => TrackedAttendanceSave(
    ({required isSaved}) => track(
      AttendanceTimeEdit(
        meeting,
        personId: editedRecord.personId,
        outcome: isSaved
            ? AttendanceTimeEditOutcome.saved
            : AttendanceTimeEditOutcome.failed,
      ),
    ),
  );
}
