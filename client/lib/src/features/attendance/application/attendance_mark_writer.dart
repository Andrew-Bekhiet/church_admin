import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance/application/attendance_undo_presenter.dart';

/// Saves that a person attended or did not, and offers to undo it.
class AttendanceMarkWriter {
  final MeetingsDAO _dao;

  const AttendanceMarkWriter(this._dao);

  Future<void> save(
    MeetingRosterEntry entry, {
    required Meeting meeting,
    required bool asServant,
    required DateTime? attendanceTime,
    required AttendanceUndoPresenter presenter,
  }) => switch (attendanceTime) {
    null => _markAbsent(entry, presenter: presenter),
    final datetime => _markPresent(
      entry,
      meeting: meeting,
      asServant: asServant,
      datetime: datetime,
      presenter: presenter,
    ),
  };

  Future<void> _markPresent(
    MeetingRosterEntry entry, {
    required Meeting meeting,
    required bool asServant,
    required DateTime datetime,
    required AttendanceUndoPresenter presenter,
  }) async {
    final record = await _dao.markAttendance(
      meetingId: meeting.id,
      personId: entry.person.id,
      asServant: asServant,
      datetime: datetime,
    );

    presenter.showUndo(
      personName: entry.person.name,
      change: AttendanceUndoableChange.markedPresent,
      onUndo: () => _dao.unmarkAttendance(attendanceRecordId: record.id),
    );
  }

  Future<void> _markAbsent(
    MeetingRosterEntry entry, {
    required AttendanceUndoPresenter presenter,
  }) async {
    final attendanceRecordId = entry.attendance?.id;
    if (attendanceRecordId == null) return;

    final record = await _dao.unmarkAttendance(
      attendanceRecordId: attendanceRecordId,
    );

    presenter.showUndo(
      personName: entry.person.name,
      change: AttendanceUndoableChange.markedAbsent,
      onUndo: () => _dao.markAttendance(
        meetingId: record.meetingId,
        personId: record.personId,
        datetime: record.datetime,
        asServant: record.asServant,
      ),
    );
  }
}
