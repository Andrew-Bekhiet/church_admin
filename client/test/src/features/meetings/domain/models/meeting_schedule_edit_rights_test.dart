import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_rights.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const primary = Service(id: 'primary', name: 'خدمة ابتدائي');

  Meeting meetingFor(MeetingAudience audience) => Meeting(
    id: 'meeting-1',
    name: 'اجتماع',
    audience: audience,
    isArchived: false,
    service: primary,
    serviceId: primary.id,
  );

  MeetingEditRights rightsOnPrimary({
    bool persons = false,
    bool servants = false,
  }) => MeetingEditRights.of(
    User(
      uid: 'user-1',
      name: 'خادم',
      permissions: const PermissionsSet.fromSet({UserPermission.approved}),
      adminOn: [
        AdminOnData(
          permissionId: 'assignment-1',
          service: primary,
          serviceAllowRecordAttendance: persons,
          serviceAllowRecordServantsAttendance: servants,
        ),
      ],
    ),
  );

  group('saving a meeting with an automatic schedule', () {
    Meeting scheduled(
      Meeting meeting, {
      bool recordsServants = false,
      bool recordsCommunion = false,
    }) => meeting.copyWith(
      autoAttendanceWeekday: DateTime.friday,
      autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
      autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 0),
      autoCommunionStartTime: recordsCommunion
          ? const TimeOfDay(hour: 7, minute: 0)
          : null,
      autoCommunionEndTime: recordsCommunion
          ? const TimeOfDay(hour: 8, minute: 0)
          : null,
      autoAttendanceRecordsServants: recordsServants,
    );
    final everyone = meetingFor(MeetingAudience.personsAndServants);
    final personsRecorder = rightsOnPrimary(persons: true);
    final servantsRecorder = rightsOnPrimary(servants: true);

    test('needs the right to record the persons it starts recording', () {
      expect(
        [
          personsRecorder.maySave(scheduled(everyone), saved: everyone),
          servantsRecorder.maySave(scheduled(everyone), saved: everyone),
        ],
        [true, false],
      );
    });

    test('needs the right to record the servants it starts recording', () {
      expect(
        personsRecorder.maySave(
          scheduled(everyone, recordsServants: true),
          saved: scheduled(everyone),
        ),
        isFalse,
      );
    });

    test('needs the right to record servants to start recording communion '
        'where they attend', () {
      final onlyPersons = meetingFor(MeetingAudience.onlyPersons);

      expect(
        [
          for (final meeting in [everyone, onlyPersons])
            personsRecorder.maySave(
              scheduled(meeting, recordsCommunion: true),
              saved: scheduled(meeting),
            ),
        ],
        [false, true],
      );
    });

    for (final (recorder, rights) in [
      ('persons', personsRecorder),
      ('servants', servantsRecorder),
    ]) {
      final recordsEveryone = scheduled(
        everyone,
        recordsServants: true,
        recordsCommunion: true,
      );
      const laterHour = TimeOfDay(hour: 12, minute: 30);
      const earlierHour = TimeOfDay(hour: 1, minute: 0);

      test('lets a recorder of $recorder rename one that records everyone, but '
          'not turn its schedule or its communion off', () {
        expect(
          [
            rights.maySave(
              recordsEveryone.copyWith(name: 'اجتماع الجمعة'),
              saved: recordsEveryone,
            ),
            rights.maySave(everyone, saved: recordsEveryone),
            rights.maySave(
              scheduled(everyone, recordsServants: true),
              saved: recordsEveryone,
            ),
          ],
          [true, false, false],
        );
      });

      for (final (change, moved) in [
        (
          'day',
          recordsEveryone.copyWith(autoAttendanceWeekday: DateTime.monday),
        ),
        (
          'attendance window',
          recordsEveryone.copyWith(autoAttendanceEndTime: laterHour),
        ),
        (
          'communion window',
          recordsEveryone.copyWith(autoCommunionStartTime: earlierHour),
        ),
      ]) {
        test('does not let a recorder of $recorder move the $change of one '
            'that records everyone', () {
          expect(rights.maySave(moved, saved: recordsEveryone), isFalse);
        });
      }
    }

    test('needs the right to record the servants it stops recording', () {
      final recordsServants = scheduled(everyone, recordsServants: true);

      expect(
        [
          for (final rights in [personsRecorder, servantsRecorder])
            rights.maySave(scheduled(everyone), saved: recordsServants),
        ],
        [false, true],
      );
    });

    test('needs the right to record the persons it stops recording', () {
      expect(
        [
          for (final rights in [personsRecorder, servantsRecorder])
            rights.maySave(everyone, saved: scheduled(everyone)),
        ],
        [true, false],
      );
    });

    test('lets a recorder of persons turn off one for persons whose servants '
        'setting was left on', () {
      final onlyPersons = meetingFor(MeetingAudience.onlyPersons);

      expect(
        personsRecorder.maySave(
          onlyPersons,
          saved: scheduled(
            onlyPersons,
            recordsServants: true,
            recordsCommunion: true,
          ),
        ),
        isTrue,
      );
    });

    test('may not open it to persons by someone who records only servants', () {
      final servantsOnly = scheduled(meetingFor(MeetingAudience.onlyServants));

      expect(
        servantsRecorder.maySave(
          servantsOnly.copyWith(audience: MeetingAudience.personsAndServants),
          saved: servantsOnly,
        ),
        isFalse,
      );
    });
  });
}
