import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:church_admin/src/features/data_analysis/data/models/meeting_day.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/utils/meeting_day_aggregation.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';

/// Unlike [PersonMeetingAttendanceAnalysis] this is not person-scoped: it
/// exposes aggregate counts across the meeting's roster rather than a single
/// person's streaks.
class MeetingAttendanceSummary {
  final Meeting meeting;

  final List<MeetingDay> days;

  late final int totalAttendances = days.totalAttendances;

  int get heldCount => days.length;

  double get averageAttendance =>
      heldCount == 0 ? 0 : totalAttendances / heldCount;

  int get peakAttendance => days.peakDayByCount?.totalCount ?? 0;

  MeetingDay? get latestDay => days.isEmpty ? null : days.last;

  MeetingAttendanceSummary({
    required this.meeting,
    required List<MeetingDay> days,
  }) : days = days.mergedByDay;

  factory MeetingAttendanceSummary.fromQueryResult(
    Query_meetingsAttendanceAnalysis_historyMeetings data,
  ) => MeetingAttendanceSummary(
    meeting: Meeting.fromJson(data.toJson()),
    days: data.days.map(MeetingDay.fromQueryResult).toList(),
  );
}
