import 'package:equatable/equatable.dart';

/// What the file would hold with the options chosen now.
sealed class AttendanceExportForecast with Equatable {
  bool get canExport;

  @override
  List<Object?> get props => const [];

  const AttendanceExportForecast();
}

final class AttendanceExportCounting extends AttendanceExportForecast {
  @override
  bool get canExport => true;

  const AttendanceExportCounting();
}

final class AttendanceExportCounted extends AttendanceExportForecast {
  final int heldDaysCount;

  /// The matching persons on today's roster; the file also holds whoever
  /// attended and left. Null when persons were not asked for or an archived
  /// meeting has no roster.
  final int? rosterPersonsCount;

  /// The servants on today's roster; null when they were not asked for or
  /// cannot be counted.
  final int? rosterServantsCount;

  /// Servants are in the file, but nobody can tell yet how many match.
  final bool hasUncountedServants;

  /// Every matching person attended in the period and has left the roster.
  final bool hasOnlyFormerPersons;

  @override
  bool get canExport => true;

  @override
  List<Object?> get props => [
    heldDaysCount,
    rosterPersonsCount,
    rosterServantsCount,
    hasUncountedServants,
    hasOnlyFormerPersons,
  ];

  const AttendanceExportCounted({
    required this.heldDaysCount,
    this.hasUncountedServants = false,
    this.hasOnlyFormerPersons = false,
    this.rosterPersonsCount,
    this.rosterServantsCount,
  });
}

final class AttendanceExportCountFailed extends AttendanceExportForecast {
  @override
  bool get canExport => true;

  const AttendanceExportCountFailed();
}

sealed class AttendanceExportBlocked extends AttendanceExportForecast {
  @override
  bool get canExport => false;

  const AttendanceExportBlocked();
}

final class AttendanceExportPeriodTooLong extends AttendanceExportBlocked {
  const AttendanceExportPeriodTooLong();
}

final class AttendanceExportWithoutDays extends AttendanceExportBlocked {
  const AttendanceExportWithoutDays();
}

final class AttendanceExportWithoutPeople extends AttendanceExportBlocked {
  /// Whether a study year or gender was chosen, which another choice can widen.
  final bool isFiltered;

  @override
  List<Object?> get props => [isFiltered];

  const AttendanceExportWithoutPeople({required this.isFiltered});
}
