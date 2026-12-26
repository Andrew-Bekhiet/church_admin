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

  /// Null when persons were not asked for or cannot be counted.
  final int? personsCount;

  /// Null when servants were not asked for or cannot be counted.
  final int? servantsCount;

  @override
  bool get canExport => true;

  @override
  List<Object?> get props => [heldDaysCount, personsCount, servantsCount];

  const AttendanceExportCounted({
    required this.heldDaysCount,
    this.personsCount,
    this.servantsCount,
  });
}

final class AttendanceExportCountFailed extends AttendanceExportForecast {
  @override
  bool get canExport => true;

  const AttendanceExportCountFailed();
}

final class AttendanceExportPeriodTooLong extends AttendanceExportForecast {
  @override
  bool get canExport => false;

  const AttendanceExportPeriodTooLong();
}

final class AttendanceExportWithoutDays extends AttendanceExportForecast {
  @override
  bool get canExport => false;

  const AttendanceExportWithoutDays();
}

final class AttendanceExportWithoutPeople extends AttendanceExportForecast {
  @override
  bool get canExport => false;

  const AttendanceExportWithoutPeople();
}
