import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

final class AttendanceRecordRights with Equatable {
  final Meeting _meeting;
  final bool canRecordPersons;
  final bool canRecordServants;

  bool get canToggleAudience =>
      _meeting.audience == MeetingAudience.personsAndServants &&
      canRecordPersons &&
      canRecordServants;

  AttendanceRosterAudienceView get initialView {
    if (_meeting.audience != MeetingAudience.personsAndServants) {
      return AttendanceRosterAudienceView.defaultFor(_meeting.audience);
    }

    if (canRecordServants && !canRecordPersons) {
      return AttendanceRosterAudienceView.servants;
    }

    return AttendanceRosterAudienceView.persons;
  }

  String get openRosterLabel =>
      '${canRecord(initialView) ? 'تسجيل' : 'عرض'} الحضور ل${_meeting.name}';

  @override
  List<Object?> get props => [_meeting, canRecordPersons, canRecordServants];

  const AttendanceRecordRights({
    required this._meeting,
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
      AttendanceRecordRights.resolve(user: user, meeting: _meeting);

  bool canRecord(AttendanceRosterAudienceView audience) => switch (audience) {
    AttendanceRosterAudienceView.persons => canRecordPersons,
    AttendanceRosterAudienceView.servants => canRecordServants,
  };
}
