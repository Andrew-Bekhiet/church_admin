import 'package:church_admin/src/features/attendance/application/attendance_grouping.dart';
import 'package:church_admin/src/features/attendance/application/attendance_presence_filter.dart';
import 'package:church_admin/src/features/attendance/application/attendance_sorting.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_section.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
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
  final AttendanceRosterAudienceView audienceView;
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

  final bool canToggleAudience;
  final bool canChangeKodasVisibility;
  final Set<DateTime> recordedDays;

  int? get absentCount => switch ((presentCount, eligibleCount)) {
    (final present?, final eligible?) => (eligible - present).clamp(
      0,
      eligible,
    ),
    _ => null,
  };

  bool get isSearching => searchQuery?.isNotEmpty ?? false;

  List<AttendanceRosterSection> get sections => switch (audienceView) {
    AttendanceRosterAudienceView.persons =>
      AttendanceRosterSection.sectionsOfPersons(entries),
    AttendanceRosterAudienceView.servants =>
      AttendanceRosterSection.sectionsOfServants(
        entries,
        listsServantsOnce: isSearching,
      ),
  };

  @override
  List<Object?> get props => [
    meeting,
    selectedDate,
    audienceView,
    presenceFilter,
    grouping,
    sort,
    rosterStatus,
    searchQuery,
    canToggleAudience,
    canChangeKodasVisibility,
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
    required this.audienceView,
    required this.canToggleAudience,
    required this.canChangeKodasVisibility,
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
