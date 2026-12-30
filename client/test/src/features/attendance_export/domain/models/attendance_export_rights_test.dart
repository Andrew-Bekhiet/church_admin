import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_rights.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/attendance_export_fixture.dart';

void main() {
  group('the rights to export the attendance of a meeting', () {
    const service = AttendanceExportFixture.service;
    final fourthYear = AttendanceExportFixture.fourthYear;
    final fifthYear = AttendanceExportFixture.fifthYear;
    const group$ = Group(id: 'group', name: 'مجموعة');
    final serviceMeeting = Meeting(
      id: 'meeting',
      name: 'اجتماع',
      audience: MeetingAudience.personsAndServants,
      isArchived: false,
      serviceId: service.id,
    );
    final groupMeeting = Meeting(
      id: 'group-meeting',
      name: 'اجتماع المجموعة',
      audience: MeetingAudience.personsAndServants,
      isArchived: false,
      groupId: group$.id,
    );

    bool canExport(User user, Meeting meeting) =>
        AttendanceExportRights.resolve(user: user, meeting: meeting).canExport;

    test('a signed-out user exports nothing', () {
      final rights = AttendanceExportRights.resolve(
        user: null,
        meeting: serviceMeeting,
      );

      expect(rights.canExport, isFalse);
    });

    test('exporting all attendance covers every meeting', () {
      final user = AttendanceExportFixture.userWith(
        permissions: {UserPermission.exportAllAttendance},
      );

      expect(canExport(user, serviceMeeting), isTrue);
      expect(canExport(user, groupMeeting), isTrue);
    });

    test("exporting the church's data does not allow exporting its "
        'attendance', () {
      final user = AttendanceExportFixture.userWith(
        permissions: {UserPermission.readAllData, UserPermission.exportAllData},
      );

      expect(canExport(user, serviceMeeting), isFalse);
    });

    test(
      'recording attendance or exporting data does not allow exporting it',
      () {
        final user = AttendanceExportFixture.userWith(
          adminOn: [
            const AdminOnData(
              permissionId: 'p',
              service: service,
              serviceAllowRecordAttendance: true,
              serviceAllowExport: true,
            ),
          ],
        );

        expect(canExport(user, serviceMeeting), isFalse);
      },
    );

    test('an export permission on a group covers its meeting only', () {
      final user = AttendanceExportFixture.userWith(
        adminOn: [
          const AdminOnData(
            permissionId: 'p',
            group: group$,
            groupAllowExportAttendance: true,
          ),
        ],
      );

      expect(canExport(user, groupMeeting), isTrue);
      expect(canExport(user, serviceMeeting), isFalse);
    });

    test('an export permission on some persons of a service leaves out the '
        'rest', () {
      final rights = AttendanceExportRights.resolve(
        user: AttendanceExportFixture.userWith(
          adminOn: [
            AdminOnData(
              permissionId: 'p',
              service: service,
              serviceStudyYearData: fourthYear,
              serviceGender: Gender.female,
              serviceAllowExportAttendance: true,
            ),
          ],
        ),
        meeting: serviceMeeting,
      );

      bool includes(StudyYear? studyYear, Gender gender) =>
          rights.includesPersonsOf(
            studyYearOrder: studyYear?.order,
            gender: gender,
          );

      expect(includes(fourthYear, Gender.female), isTrue);
      expect(includes(fifthYear, Gender.female), isFalse);
      expect(includes(fourthYear, Gender.male), isFalse);
      expect(includes(null, Gender.female), isFalse);
    });
  });
}
