import 'dart:ui';

import 'package:church_admin/church_admin.dart';

class MeetingsAttendanceAnalysis {
  static int compareStudyYearGenderKeys((int?, Gender) a, (int?, Gender) b) {
    final studyYearCompare = (a.$1 ?? -1).compareTo(b.$1 ?? -1);
    if (studyYearCompare != 0) return studyYearCompare;

    return _genderRank(a.$2).compareTo(_genderRank(b.$2));
  }

  static int _genderRank(Gender gender) => switch (gender) {
    Gender.male => 0,
    Gender.female => 1,
    Gender.any => 2,
  };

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
