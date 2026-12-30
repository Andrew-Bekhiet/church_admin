import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_failure.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_forecast.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_options.dart';
import 'package:church_admin/src/features/data_export/domain/models/data_export_file.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:equatable/equatable.dart';

sealed class AttendanceExportState with Equatable {
  final AttendanceExportOptions options;

  @override
  List<Object?> get props => [options];

  const AttendanceExportState({required this.options});
}

final class AttendanceExportChoosing extends AttendanceExportState {
  /// The years of the persons this servant may export; empty until they load.
  final List<StudyYear> studyYears;

  /// Every day the meeting was ever held; empty until they load.
  final Set<DateTime> heldDays;
  final AttendanceExportForecast forecast;

  @override
  List<Object?> get props => [...super.props, studyYears, heldDays, forecast];

  const AttendanceExportChoosing({
    required this.forecast,
    required super.options,
    this.studyYears = const [],
    this.heldDays = const {},
  });
}

final class AttendanceExportInProgress extends AttendanceExportState {
  final double? downloadProgress;

  @override
  List<Object?> get props => [...super.props, downloadProgress];

  const AttendanceExportInProgress({
    required super.options,
    this.downloadProgress,
  });
}

final class AttendanceExportCompleted extends AttendanceExportState {
  final DataExportFile file;

  @override
  List<Object?> get props => [...super.props, file];

  const AttendanceExportCompleted({required this.file, required super.options});
}

final class AttendanceExportFailed extends AttendanceExportState {
  final AttendanceExportFailure failure;

  @override
  List<Object?> get props => [...super.props, failure];

  const AttendanceExportFailed({required this.failure, required super.options});
}
