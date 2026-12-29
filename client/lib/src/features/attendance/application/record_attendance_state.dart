import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

sealed class RecordAttendanceState with Equatable {
  @override
  List<Object?> get props => [];
  const RecordAttendanceState();
}

final class RecordAttendanceLoading extends RecordAttendanceState {
  const RecordAttendanceLoading();
}

enum RosterStatus { loading, ready, error }

final class RecordAttendanceLoaded extends RecordAttendanceState {
  final Meeting meeting;
  final DateTime selectedDate;
  final AttendanceRosterAccess access;
  final AttendancePresenceFilter presenceFilter;
  final AttendanceGrouping grouping;
  final AttendanceSorting sort;
  final String? searchQuery;

  final RosterStatus rosterStatus;
  final List<MeetingRosterEntry> entries;
  final List<String> gutterLetters;
  final int streakWindowDays;

  final int? presentCount;
  final int? eligibleCount;

  final Set<DateTime> recordedDays;

  AttendanceRosterAudienceView get audienceView => access.audienceView;
  bool get canToggleAudience => access.canToggleAudience;
  AttendanceRecordingMode get mode => access.mode;

  bool get haveDayRecordsArrived => presentCount != null;

  int? get absentCount => switch ((presentCount, eligibleCount)) {
    (final present?, final eligible?) => (eligible - present).clamp(
      0,
      eligible,
    ),
    _ => null,
  };

  @override
  List<Object?> get props => [
    meeting,
    selectedDate,
    access,
    presenceFilter,
    grouping,
    sort,
    rosterStatus,
    searchQuery,
    recordedDays,
    entries,
    gutterLetters,
    streakWindowDays,
    presentCount,
    eligibleCount,
  ];

  const RecordAttendanceLoaded({
    required this.meeting,
    required this.selectedDate,
    required this.access,
    required this.presenceFilter,
    required this.grouping,
    required this.sort,
    required this.rosterStatus,
    required this.entries,
    required this.gutterLetters,
    required this.presentCount,
    required this.eligibleCount,
    required this.streakWindowDays,
    this.recordedDays = const {},
    this.searchQuery,
  });
}
