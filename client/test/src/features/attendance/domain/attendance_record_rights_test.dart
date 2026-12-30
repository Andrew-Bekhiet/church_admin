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

  for (final (
        description,
        canRecordPersons,
        canRecordServants,
        audience,
        canRecordSomeone,
      )
      in [
        (
          'the persons right lets someone be recorded at a meeting of persons',
          true,
          false,
          MeetingAudience.onlyPersons,
          true,
        ),
        (
          'the persons right does not let anyone be recorded at a meeting of servants',
          true,
          false,
          MeetingAudience.onlyServants,
          false,
        ),
        (
          'the servants right does not let anyone be recorded at a meeting of persons',
          false,
          true,
          MeetingAudience.onlyPersons,
          false,
        ),
        (
          'the persons right lets someone be recorded at a meeting of both',
          true,
          false,
          MeetingAudience.personsAndServants,
          true,
        ),
        (
          'the servants right lets someone be recorded at a meeting of both',
          false,
          true,
          MeetingAudience.personsAndServants,
          true,
        ),
      ]) {
    test(description, () {
      final rights = AttendanceRecordRights(
        meeting: meetingFor(audience),
        canRecordPersons: canRecordPersons,
        canRecordServants: canRecordServants,
      );

      expect(rights.canRecordSomeone, canRecordSomeone);
    });
  }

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
