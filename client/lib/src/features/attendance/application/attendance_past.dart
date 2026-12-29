import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange, DateUtils;

/// What was recorded for a meeting on the days before the one on the screen.
class AttendancePast {
  final MeetingsDAO _dao;

  const AttendancePast(this._dao);

  Future<Set<DateTime>> recordedDaysOf(Meeting meeting) async {
    final analysis = await _dao.getMeetingsAttendanceAnalysis(
      subject: MeetingAnalysisSubject(meeting),
      range: DateTimeRange(start: DateTime(2019), end: DateTime.now()),
    );

    return {
      for (final day in analysis.aggregateDays)
        if (day.totalCount > 0) DateUtils.dateOnly(day.day),
    };
  }

  /// Ends the day before [day], so that marking attendance on it does not
  /// change the track record the user sees.
  Future<Map<String, PersonMeetingAttendanceAnalysis>> trackRecordsBefore(
    DateTime day, {
    required Meeting meeting,
    required int windowDays,
    required bool asServant,
  }) async {
    final analyses = await _dao.getAttendanceAnalyses(
      meeting: meeting,
      range: DateTimeRange(
        start: DateUtils.addDaysToDate(day, -windowDays),
        end: DateUtils.addDaysToDate(day, -1),
      ),
      asServant: asServant,
    );

    return {for (final analysis in analyses) analysis.personId: analysis};
  }
}
