part of 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';

sealed class AttendanceExportAnalyticsEvent extends AnalyticsEvent {
  @override
  String get category => 'attendance_export';

  const AttendanceExportAnalyticsEvent();
}

final class AttendanceExportStart extends AttendanceExportAnalyticsEvent {
  final Meeting meeting;
  final AttendanceExportOptions options;

  @override
  String get objectAction => 'export_start';

  @override
  Json get properties => {
    'meeting_id': meeting.id,
    'audience': options.audience.name,
    'range_days': options.period.range.inclusiveCalendarDays,
    'has_study_year_filter': options.studyYears.isNotEmpty,
    'has_gender_filter': options.gender != Gender.any,
  };

  const AttendanceExportStart(this.meeting, this.options);
}

final class AttendanceExportFinish extends AttendanceExportAnalyticsEvent {
  final Duration duration;

  /// Null when the file was saved.
  final AttendanceExportFailure? failure;

  @override
  String get objectAction => 'export_finish';

  @override
  Json get properties => {
    'is_success': failure == null,
    'failure': ?failure?.name,
    'duration_seconds': duration.inSeconds,
  };

  const AttendanceExportFinish({required this.duration, this.failure});
}

final class AttendanceExportFileOpen extends AttendanceExportAnalyticsEvent {
  @override
  String get objectAction => 'file_open';

  const AttendanceExportFileOpen();
}

final class AttendanceExportFileShare extends AttendanceExportAnalyticsEvent {
  @override
  String get objectAction => 'file_share';

  const AttendanceExportFileShare();
}
