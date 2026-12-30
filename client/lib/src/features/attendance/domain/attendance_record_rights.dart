import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/attendance/domain/record_attendance_scope.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';

final class AttendanceRecordRights {
  static const AttendanceRecordRights none = AttendanceRecordRights(
    canRecordPersons: false,
    canRecordServants: false,
  );

  final bool canRecordPersons;
  final bool canRecordServants;

  bool get canToggleAudience => canRecordPersons && canRecordServants;

  const AttendanceRecordRights({
    required this.canRecordPersons,
    required this.canRecordServants,
  });

  factory AttendanceRecordRights.resolve({
    required User? user,
    required Meeting meeting,
  }) {
    final permissions = user?.permissions;
    final canReadAll = permissions?.readAllData ?? false;

    bool canRecordPersons =
        canReadAll && (permissions?.recordAllAttendance ?? false);
    bool canRecordServants =
        canReadAll && (permissions?.recordAllServantsAttendance ?? false);

    for (final adminOn in user?.adminOn ?? const <AdminOnData>[]) {
      final scope = RecordAttendanceScope.fromAdminOnData(adminOn);
      if (scope == null || !scope.coversMeeting(meeting)) continue;

      canRecordPersons = canRecordPersons || scope.canRecordPersons;
      canRecordServants = canRecordServants || scope.canRecordServants;
    }

    return AttendanceRecordRights(
      canRecordPersons: canRecordPersons,
      canRecordServants: canRecordServants,
    );
  }

  bool canRecordSomeoneAt(Meeting meeting) =>
      meeting.audience.includesPersons && canRecordPersons ||
      meeting.audience.includesServants && canRecordServants;

  AttendanceRosterAudienceView initialViewFor(Meeting meeting) {
    if (meeting.audience != MeetingAudience.personsAndServants) {
      return AttendanceRosterAudienceView.defaultFor(meeting.audience);
    }

    if (canRecordServants && !canRecordPersons) {
      return AttendanceRosterAudienceView.servants;
    }

    return AttendanceRosterAudienceView.persons;
  }

  bool canToggleAudienceOf(Meeting meeting) =>
      meeting.audience == MeetingAudience.personsAndServants &&
      canToggleAudience;
}
