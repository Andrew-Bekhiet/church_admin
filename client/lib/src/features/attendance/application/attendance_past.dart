import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange, DateUtils;

/// What was recorded for a meeting on the days before the one on the screen.
class AttendancePast {
  final MeetingsDAO _dao;

  const AttendancePast(this._dao);

  Future<Set<DateTime>> recordedDaysOf(Meeting meeting) async {
    final analysis = await _dao.getFullAttendanceAnalysis(meeting);

    return analysis.heldDays;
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
