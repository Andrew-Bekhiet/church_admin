import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange, DateUtils;

/// What was recorded for a meeting on the days before the one on the screen.
class AttendancePast {
  final MeetingsDAO _dao;

  Set<DateTime> _recordedDays = const {};

  int _latestTrackRequestId = 0;
  Map<String, PersonMeetingAttendanceAnalysis> _trackRecords = const {};

  Set<DateTime> get recordedDays => _recordedDays;

  /// By the id of the person.
  Map<String, PersonMeetingAttendanceAnalysis> get trackRecords =>
      _trackRecords;

  AttendancePast(this._dao);

  void clear() {
    _recordedDays = const {};
    clearTrackRecords();
  }

  void clearTrackRecords() => _trackRecords = const {};

  void addRecordedDay(DateTime day) => _recordedDays = {..._recordedDays, day};

  Future<void> loadRecordedDaysOf(Meeting meeting) async {
    final analysis = await _dao.getMeetingsAttendanceAnalysis(
      subject: MeetingAnalysisSubject(meeting),
      range: DateTimeRange(start: DateTime(2019), end: DateTime.now()),
    );

    _recordedDays = {...analysis.attendedDays, ..._recordedDays};
  }

  /// Ends the day before [day], so that marking attendance on it does not
  /// change the track record the user sees. Only the latest request counts.
  Future<void> loadTrackRecordsBefore(
    DateTime day, {
    required Meeting meeting,
    required int windowDays,
    required bool asServant,
  }) async {
    final requestId = ++_latestTrackRequestId;

    try {
      final analyses = await _dao.getAttendanceAnalyses(
        meeting: meeting,
        range: DateTimeRange(
          start: DateUtils.addDaysToDate(day, -windowDays),
          end: DateUtils.addDaysToDate(day, -1),
        ),
        asServant: asServant,
      );
      if (requestId != _latestTrackRequestId) return;

      _trackRecords = {
        for (final analysis in analyses) analysis.personId: analysis,
      };
    } catch (_) {
      if (requestId == _latestTrackRequestId) clearTrackRecords();

      rethrow;
    }
  }
}
