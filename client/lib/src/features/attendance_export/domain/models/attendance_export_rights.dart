import 'package:church_admin/church_admin.dart';

/// Whose attendance in a meeting the servant may take out of the app.
class AttendanceExportRights {
  final bool _canExportEveryone;
  final List<ServiceAttendanceScope> _exportableServiceScopes;

  bool get canExport =>
      _canExportEveryone || _exportableServiceScopes.isNotEmpty;

  const AttendanceExportRights._({
    this._canExportEveryone = false,
    this._exportableServiceScopes = const [],
  });

  factory AttendanceExportRights.resolve({
    required User? user,
    required Meeting meeting,
  }) {
    final permissions = user?.permissions;
    if (permissions != null &&
        permissions.readAllData &&
        permissions.exportAllData) {
      return const AttendanceExportRights._(canExportEveryone: true);
    }

    final exportableScopes = [
      for (final adminOn in user?.adminOn ?? const <AdminOnData>[])
        if ((adminOn.serviceAllowExport ?? false) ||
            (adminOn.groupAllowExport ?? false))
          ?RecordAttendanceScope.fromAdminOnData(adminOn),
    ].where((scope) => scope.coversMeeting(meeting));

    return AttendanceExportRights._(
      canExportEveryone: exportableScopes.any(
        (scope) => scope is GroupAttendanceScope,
      ),
      exportableServiceScopes: exportableScopes
          .whereType<ServiceAttendanceScope>()
          .toList(),
    );
  }

  bool includesPerson(Person person) =>
      _canExportEveryone ||
      _exportableServiceScopes.any(
        (scope) =>
            (scope.studyYear == null ||
                scope.studyYear?.order == person.studyYear?.order) &&
            (scope.gender == Gender.any || scope.gender == person.gender),
      );
}
