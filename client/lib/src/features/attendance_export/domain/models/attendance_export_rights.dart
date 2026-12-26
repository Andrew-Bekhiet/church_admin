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
    if (user?.permissions.exportAllAttendance ?? false) {
      return const AttendanceExportRights._(canExportEveryone: true);
    }

    final exportableServiceScopes = <ServiceAttendanceScope>[];
    for (final adminOn in user?.adminOn ?? const <AdminOnData>[]) {
      final canExport =
          (adminOn.serviceAllowExportAttendance ?? false) ||
          (adminOn.groupAllowExportAttendance ?? false);
      final scope = RecordAttendanceScope.fromAdminOnData(adminOn);
      if (!canExport || scope == null || !scope.coversMeeting(meeting)) {
        continue;
      }

      switch (scope) {
        case GroupAttendanceScope():
          return const AttendanceExportRights._(canExportEveryone: true);

        case ServiceAttendanceScope():
          exportableServiceScopes.add(scope);
      }
    }

    return AttendanceExportRights._(
      exportableServiceScopes: exportableServiceScopes,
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
