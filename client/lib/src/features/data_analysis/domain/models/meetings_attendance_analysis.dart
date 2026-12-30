import 'dart:ui';

import 'package:church_admin/src/features/data_analysis/data/models/meeting_day.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meeting_attendance_summary.dart';
import 'package:church_admin/src/features/data_analysis/utils/meeting_day_aggregation.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;

class MeetingsAttendanceAnalysis {
  final String title;
  final Color? color;
  final List<MeetingAttendanceSummary> meetings;

  /// Merged by date so a service running several meetings on the same day
  /// shows a single combined point.
  late final List<MeetingDay> aggregateDays = meetings
      .expand((m) => m.days)
      .mergedByDay;

  late final int totalAttendances = meetings.fold(
    0,
    (sum, m) => sum + m.totalAttendances,
  );

  Set<DateTime> get attendedDays => {
    for (final day in aggregateDays)
      if (day.totalCount > 0) DateUtils.dateOnly(day.day),
  };

  int get heldCount => aggregateDays.length;

  double get averageAttendance =>
      heldCount == 0 ? 0 : totalAttendances / heldCount;

  int get peakAttendance => aggregateDays.peakDayByCount?.totalCount ?? 0;

  MeetingDay? get peakDay => aggregateDays.peakDayByCount;

  MeetingDay? get latestDay => aggregateDays.lastOrNull;

  bool get hasMeetingBreakdown => meetings.length > 1;

  MeetingsAttendanceAnalysis({
    required this.title,
    required this.meetings,
    this.color,
  });
}
