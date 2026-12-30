part of 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';

sealed class AttendanceExportAnalyticsEvent extends AnalyticsEvent {
  @override
  String get category => 'attendance_export';

  const AttendanceExportAnalyticsEvent();
}

sealed class AttendanceExportOptionsEvent
    extends AttendanceExportAnalyticsEvent {
  final Meeting meeting;
  final AttendanceExportOptions options;

  @override
  Json get properties => {
    'meeting_id': meeting.id,
    'audience': options.audience.name,
    'range_preset': switch (options.period) {
      TodayDateTimeRangePreset() => 'today',
      SingleDayDateTimeRangePreset() => 'singleDay',
      PastMonthDateTimeRangePreset() => 'pastMonth',
      PastQuarterDateTimeRangePreset() => 'pastQuarter',
      PastYearDateTimeRangePreset() => 'pastYear',
      CustomDateTimeRangePreset() => 'custom',
    },
    'range_days': options.period.range.inclusiveCalendarDays,
    'has_study_year_filter': options.studyYears.isNotEmpty,
    'has_gender_filter': options.gender != Gender.any,
  };

  const AttendanceExportOptionsEvent({
    required this.meeting,
    required this.options,
  });
}

final class AttendanceExportStart extends AttendanceExportOptionsEvent {
  @override
  String get objectAction => 'export_start';

  const AttendanceExportStart(Meeting meeting, AttendanceExportOptions options)
    : super(meeting: meeting, options: options);
}

final class AttendanceExportBlock extends AttendanceExportOptionsEvent {
  final AttendanceExportBlocked forecast;

  @override
  String get objectAction => 'export_block';

  @override
  Json get properties => {
    ...super.properties,
    'reason': switch (forecast) {
      AttendanceExportPeriodTooLong() => 'periodTooLong',
      AttendanceExportWithoutDays() => 'noAttendanceDays',
      AttendanceExportWithoutPeople() => 'noMatchingPeople',
    },
  };

  const AttendanceExportBlock({
    required this.forecast,
    required super.meeting,
    required super.options,
  });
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

final class AttendanceExportFileOpenFail
    extends AttendanceExportAnalyticsEvent {
  final AttendanceExportFileOpenFailure failure;

  @override
  String get objectAction => 'file_open_fail';

  @override
  Json get properties => {'reason': failure.name};

  const AttendanceExportFileOpenFail(this.failure);
}

final class AttendanceExportFileShare extends AttendanceExportAnalyticsEvent {
  @override
  String get objectAction => 'file_share';

  const AttendanceExportFileShare();
}
