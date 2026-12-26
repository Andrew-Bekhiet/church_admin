import 'package:church_admin/church_admin.dart';

/// Whose attendance in a meeting the servant may take out of the app.
class AttendanceExportRights {
  final bool _canExportAllAttendance;
  final List<MeetingAttendanceScope> _exportableScopes;

  bool get canExport => _canExportAllAttendance || _exportableScopes.isNotEmpty;

  const AttendanceExportRights._({
    required this._canExportAllAttendance,
    required this._exportableScopes,
  });

  factory AttendanceExportRights.resolve({
    required User? user,
    required Meeting meeting,
  }) => AttendanceExportRights._(
    canExportAllAttendance: user?.permissions.exportAllAttendance ?? false,
    exportableScopes: [
      for (final adminOn in user?.adminOn ?? const <AdminOnData>[])
        if (adminOn.allowsExportingAttendance)
          if (MeetingAttendanceScope.fromAdminOnData(adminOn) case final scope?
              when scope.coversMeeting(meeting))
            scope,
    ],
  );

  bool includesPersonsOf({
    required int? studyYearOrder,
    required Gender gender,
  }) =>
      _canExportAllAttendance ||
      _exportableScopes.any(
        (scope) => scope.includesPersonsOf(
          studyYearOrder: studyYearOrder,
          gender: gender,
        ),
      );
}
