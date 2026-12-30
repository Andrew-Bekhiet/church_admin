import 'package:church_admin/src/features/attendance/domain/meeting_attendance_scope.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';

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
