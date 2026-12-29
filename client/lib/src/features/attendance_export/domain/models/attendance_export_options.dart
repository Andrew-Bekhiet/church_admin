import 'package:church_admin/src/core/services/attendance_export_request.dart';
import 'package:church_admin/src/core/utils/date_time_extensions.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:meta/meta.dart';

/// What the servant chose to put in the file; no study years means all of them.
@immutable
class AttendanceExportOptions with Equatable {
  /// `exportAttendance` refuses anything longer.
  static const int longestPeriodInDays = 366;

  final DateTimeRangePreset period;
  final MeetingAudience audience;
  final Set<int> studyYears;
  final Gender gender;

  bool get isPeriodTooLong =>
      period.range.inclusiveCalendarDays > longestPeriodInDays;

  bool get isFiltered => studyYears.isNotEmpty || gender != Gender.any;

  @override
  List<Object?> get props => [period, audience, studyYears, gender];

  const AttendanceExportOptions({
    required this.period,
    required this.audience,
    this.studyYears = const {},
    this.gender = Gender.any,
  });

  bool includesDay(DateTime day) =>
      !day.isBefore(DateUtils.dateOnly(period.range.start)) &&
      !day.isAfter(DateUtils.dateOnly(period.range.end));

  bool includesPersonsOf({
    required int? studyYearOrder,
    required Gender gender,
  }) =>
      (studyYears.isEmpty || studyYears.contains(studyYearOrder)) &&
      (this.gender == Gender.any || this.gender == gender);

  /// A group's servants serve all of it, so no year or gender narrows them.
  bool canBeFilteredIn(Meeting meeting) =>
      meeting.groupId == null || audience.includesPersons;

  AttendanceExportRequest createRequestFor(Meeting meeting) =>
      AttendanceExportRequest(
        meetingId: meeting.id,
        audience: audience.name,
        firstDay: period.range.start,
        lastDay: period.range.end,
        studyYears: studyYears,
        isMale: gender.isMale,
      );

  AttendanceExportOptions copyWith({
    DateTimeRangePreset? period,
    MeetingAudience? audience,
    Set<int>? studyYears,
    Gender? gender,
  }) => AttendanceExportOptions(
    period: period ?? this.period,
    audience: audience ?? this.audience,
    studyYears: studyYears ?? this.studyYears,
    gender: gender ?? this.gender,
  );
}
