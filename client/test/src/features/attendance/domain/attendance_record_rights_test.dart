import 'package:church_admin/src/features/attendance/domain/attendance_record_rights.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Meeting meetingFor(MeetingAudience audience) => Meeting(
    id: 'meeting-1',
    name: 'اجتماع ثانوي',
    audience: audience,
    isArchived: false,
  );

  for (final (audience, canToggleAudience) in [
    (MeetingAudience.onlyPersons, false),
    (MeetingAudience.onlyServants, false),
    (MeetingAudience.personsAndServants, true),
  ]) {
    test(
      'both rights ${canToggleAudience ? 'let' : 'do not let'} the servant '
      'switch audience at a meeting of ${audience.name}',
      () {
        final rights = AttendanceRecordRights(
          meeting: meetingFor(audience),
          canRecordPersons: true,
          canRecordServants: true,
        );

        expect(rights.canToggleAudience, canToggleAudience);
      },
    );
  }
}
