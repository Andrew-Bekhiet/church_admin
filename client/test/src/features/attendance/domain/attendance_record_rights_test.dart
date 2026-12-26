import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance/domain/attendance_record_rights.dart';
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
        expectedLabel,
      )
      in [
        (
          'the persons right offers to record a meeting of persons',
          true,
          false,
          MeetingAudience.onlyPersons,
          'تسجيل الحضور لاجتماع ثانوي',
        ),
        (
          'the persons right only offers to view a meeting of servants',
          true,
          false,
          MeetingAudience.onlyServants,
          'عرض الحضور لاجتماع ثانوي',
        ),
        (
          'the servants right only offers to view a meeting of persons',
          false,
          true,
          MeetingAudience.onlyPersons,
          'عرض الحضور لاجتماع ثانوي',
        ),
        (
          'the persons right offers to record a meeting of both',
          true,
          false,
          MeetingAudience.personsAndServants,
          'تسجيل الحضور لاجتماع ثانوي',
        ),
        (
          'the servants right offers to record a meeting of both',
          false,
          true,
          MeetingAudience.personsAndServants,
          'تسجيل الحضور لاجتماع ثانوي',
        ),
      ]) {
    test(description, () {
      final rights = AttendanceRecordRights(
        meeting: meetingFor(audience),
        canRecordPersons: canRecordPersons,
        canRecordServants: canRecordServants,
      );

      expect(rights.openRosterLabel, expectedLabel);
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
