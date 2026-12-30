import 'package:church_admin/src/features/attendance/application/live_records.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';

/// The attendance records of the day on screen, by person and by whether he
/// came as a servant.
final class LiveAttendance
    extends LiveRecords<(String personId, bool asServant), AttendanceRecord> {
  LiveAttendance() : super(keyOf: (r) => (r.personId, r.asServant));

  /// Shows the person of [key] as present at [time], or as absent without one,
  /// until the server confirms it.
  void beginOptimisticMark(
    (String personId, bool asServant) key, {
    required String meetingId,
    required DateTime? time,
  }) {
    final (personId, asServant) = key;
    beginOptimistic(
      key,
      time == null
          ? null
          : AttendanceRecord(
              id: meetingId,
              meetingId: meetingId,
              personId: personId,
              datetime: time,
              asServant: asServant,
            ),
    );
  }

  List<MeetingRosterEntry> applyTo(
    List<MeetingRosterEntry> roster, {
    required Map<String, PersonMeetingAttendanceAnalysis> personsAnalyses,
  }) => [
    for (final entry in roster)
      entry.copyWith(
        attendanceRecord: effectiveRecord((entry.person.id, entry.asServant)),
        personAttendanceAnalysis: personsAnalyses[entry.person.id],
      ),
  ];

  /// Null until the records of the day arrive.
  int? presentCountOf(List<MeetingRosterEntry> entries) =>
      haveServerRecordsArrived ? entries.where((e) => e.attended).length : null;
}
