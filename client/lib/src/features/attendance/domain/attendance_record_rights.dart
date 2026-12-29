import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/attendance/domain/record_attendance_scope.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:equatable/equatable.dart';

final class AttendanceRecordRights with Equatable {
  final Meeting meeting;
  final bool canRecordPersons;
  final bool canRecordServants;

  bool get canToggleAudience =>
      meeting.audience == MeetingAudience.personsAndServants &&
      canRecordPersons &&
      canRecordServants;

  AttendanceRosterAudienceView get initialView {
    if (meeting.audience != MeetingAudience.personsAndServants) {
      return AttendanceRosterAudienceView.defaultFor(meeting.audience);
    }

    if (canRecordServants && !canRecordPersons) {
      return AttendanceRosterAudienceView.servants;
    }

    return AttendanceRosterAudienceView.persons;
  }

  @override
  List<Object?> get props => [meeting, canRecordPersons, canRecordServants];

  const AttendanceRecordRights({
    required this.meeting,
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
      meeting: meeting,
      canRecordPersons: canRecordPersons,
      canRecordServants: canRecordServants,
    );
  }

  AttendanceRecordRights resolvedAgainFor(User? user) =>
      AttendanceRecordRights.resolve(user: user, meeting: meeting);

  bool canRecord(AttendanceRosterAudienceView audience) => switch (audience) {
    AttendanceRosterAudienceView.persons => canRecordPersons,
    AttendanceRosterAudienceView.servants => canRecordServants,
  };
}
