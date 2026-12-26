import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance/domain/attendance_record_rights.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const personsOnly = AttendanceRecordRights(
    canRecordPersons: true,
    canRecordServants: false,
  );
  const servantsOnly = AttendanceRecordRights(
    canRecordPersons: false,
    canRecordServants: true,
  );

  for (final (description, rights, audience, expectedLabel) in [
    (
      'the persons right offers to record a meeting of persons',
      personsOnly,
      MeetingAudience.onlyPersons,
      'تسجيل الحضور لاجتماع ثانوي',
    ),
    (
      'the persons right only offers to view a meeting of servants',
      personsOnly,
      MeetingAudience.onlyServants,
      'عرض الحضور لاجتماع ثانوي',
    ),
    (
      'the servants right only offers to view a meeting of persons',
      servantsOnly,
      MeetingAudience.onlyPersons,
      'عرض الحضور لاجتماع ثانوي',
    ),
    (
      'either right offers to record a meeting of both',
      servantsOnly,
      MeetingAudience.personsAndServants,
      'تسجيل الحضور لاجتماع ثانوي',
    ),
  ]) {
    test(description, () {
      final meeting = Meeting(
        id: 'meeting-1',
        name: 'اجتماع ثانوي',
        audience: audience,
        isArchived: false,
      );

      expect(rights.openRosterLabelFor(meeting), expectedLabel);
    });
  }
}
