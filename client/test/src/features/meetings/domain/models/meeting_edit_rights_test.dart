import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const primary = Service(id: 'primary', name: 'خدمة ابتدائي');
  const choir = Group(id: 'choir', name: 'كورال');
  final fourthGrade = StudyYear(order: 4, name: 'رابعة ابتدائي');
  final fifthGrade = StudyYear(order: 5, name: 'خامسة ابتدائي');

  Meeting meetingFor(
    MeetingAudience audience, {
    int? studyYear,
    Gender gender = Gender.any,
  }) => Meeting(
    id: 'meeting-1',
    name: 'اجتماع',
    audience: audience,
    isArchived: false,
    service: primary,
    serviceId: primary.id,
    serviceStudyYear: studyYear,
    serviceGender: gender,
  );

  MeetingEditRights rightsOf({
    Set<UserPermission> permissions = const {},
    List<AdminOnData> adminOn = const [],
  }) => MeetingEditRights.of(
    User(
      uid: 'user-1',
      name: 'خادم',
      permissions: PermissionsSet.fromSet({
        UserPermission.approved,
        ...permissions,
      }),
      adminOn: adminOn,
    ),
  );

  AdminOnData onPrimary({
    bool persons = false,
    bool servants = false,
    StudyYear? studyYear,
    Gender gender = Gender.any,
  }) => AdminOnData(
    permissionId: 'assignment-${studyYear?.order}-${gender.name}',
    service: primary,
    serviceStudyYearData: studyYear,
    serviceGender: gender,
    serviceAllowRecordAttendance: persons,
    serviceAllowRecordServantsAttendance: servants,
  );

  List<MeetingAudience> editableAudiences(MeetingEditRights rights) => [
    for (final audience in MeetingAudience.values)
      if (rights.mayEdit(meetingFor(audience))) audience,
  ];

  group('the meetings a servant may edit', () {
    test('are none when their assignment records no attendance', () {
      expect(editableAudiences(rightsOf(adminOn: [onPrimary()])), isEmpty);
    });

    test('are none with church-wide recording that cannot read all data', () {
      final rights = rightsOf(
        permissions: {
          UserPermission.recordAllAttendance,
          UserPermission.recordAllServantsAttendance,
        },
      );

      expect(editableAudiences(rights), isEmpty);
    });

    for (final (recorder, rights) in [
      ('of the service', rightsOf(adminOn: [onPrimary(persons: true)])),
      (
        'of the whole church',
        rightsOf(
          permissions: {
            UserPermission.readAllData,
            UserPermission.recordAllAttendance,
          },
        ),
      ),
    ]) {
      test('are those with persons, for a recorder of persons $recorder', () {
        expect(editableAudiences(rights), [
          MeetingAudience.onlyPersons,
          MeetingAudience.personsAndServants,
        ]);
      });
    }

    for (final (recorder, rights) in [
      ('of the service', rightsOf(adminOn: [onPrimary(servants: true)])),
      (
        'of the whole church',
        rightsOf(
          permissions: {
            UserPermission.readAllData,
            UserPermission.recordAllServantsAttendance,
          },
        ),
      ),
    ]) {
      test('are those with servants, for a recorder of servants $recorder', () {
        expect(editableAudiences(rights), [
          MeetingAudience.onlyServants,
          MeetingAudience.personsAndServants,
        ]);
      });
    }

    test('are only those whose study year and gender are all theirs', () {
      final rights = rightsOf(
        adminOn: [
          onPrimary(persons: true, studyYear: fourthGrade, gender: Gender.male),
        ],
      );
      const audience = MeetingAudience.onlyPersons;

      expect(
        [
          rights.mayEdit(
            meetingFor(audience, studyYear: 4, gender: Gender.male),
          ),
          rights.mayEdit(meetingFor(audience, studyYear: 4)),
          rights.mayEdit(
            meetingFor(audience, studyYear: 5, gender: Gender.male),
          ),
          rights.mayEdit(meetingFor(audience, gender: Gender.male)),
        ],
        [true, false, false, false],
      );
    });

    test('include those of a group they record', () {
      const choirMeeting = Meeting(
        id: 'meeting-2',
        name: 'تدريب الكورال',
        audience: MeetingAudience.onlyPersons,
        isArchived: false,
        group: choir,
        groupId: 'choir',
      );
      final onChoir = rightsOf(
        adminOn: const [
          AdminOnData(
            permissionId: 'assignment-1',
            group: choir,
            groupAllowRecordAttendance: true,
          ),
        ],
      );
      final onPrimaryOnly = rightsOf(adminOn: [onPrimary(persons: true)]);

      expect(
        [onChoir.mayEdit(choirMeeting), onPrimaryOnly.mayEdit(choirMeeting)],
        [true, false],
      );
    });
  });

  group('changing who a meeting is for', () {
    for (final (recorder, rights, saved, allowed) in [
      (
        'persons',
        rightsOf(adminOn: [onPrimary(persons: true)]),
        MeetingAudience.personsAndServants,
        [MeetingAudience.personsAndServants],
      ),
      (
        'persons',
        rightsOf(adminOn: [onPrimary(persons: true)]),
        MeetingAudience.onlyPersons,
        [MeetingAudience.onlyPersons],
      ),
      (
        'servants',
        rightsOf(adminOn: [onPrimary(servants: true)]),
        MeetingAudience.personsAndServants,
        [MeetingAudience.personsAndServants],
      ),
      (
        'servants',
        rightsOf(adminOn: [onPrimary(servants: true)]),
        MeetingAudience.onlyServants,
        [MeetingAudience.onlyServants],
      ),
      for (final audience in MeetingAudience.values)
        (
          'both',
          rightsOf(adminOn: [onPrimary(persons: true, servants: true)]),
          audience,
          MeetingAudience.values,
        ),
    ]) {
      test('takes the right to record whoever it adds to or leaves out of a '
          'meeting for ${saved.name}, for a recorder of $recorder', () {
        final savedMeeting = meetingFor(saved);

        expect(
          MeetingAudience.values.where(
            (audience) => rights.maySave(
              savedMeeting.copyWith(audience: audience),
              saved: savedMeeting,
            ),
          ),
          allowed,
        );
      });
    }

    test('lets a recorder of persons create a meeting for them alone', () {
      final rights = rightsOf(adminOn: [onPrimary(persons: true)]);

      expect(
        rights.maySave(meetingFor(MeetingAudience.onlyPersons), saved: null),
        isTrue,
      );
    });
  });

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
    final personsRecorder = rightsOf(adminOn: [onPrimary(persons: true)]);
    final servantsRecorder = rightsOf(adminOn: [onPrimary(servants: true)]);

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

  group('creating a meeting in a service', () {
    const inPrimary = CreateMeetingInService(service: primary);

    test('is open to whoever records some of it, and to nobody else', () {
      final recordsOneYear = rightsOf(
        adminOn: [onPrimary(persons: true, studyYear: fourthGrade)],
      );
      final recordsNobody = rightsOf(adminOn: [onPrimary()]);

      expect(
        [
          recordsOneYear.mayCreateSomeMeetingFor(inPrimary),
          recordsNobody.mayCreateSomeMeetingFor(inPrimary),
        ],
        [true, false],
      );
    });

    test('is limited to the study years the servant records, in order', () {
      final rights = rightsOf(
        adminOn: [
          onPrimary(persons: true, studyYear: fifthGrade),
          onPrimary(persons: true, studyYear: fourthGrade),
          onPrimary(studyYear: StudyYear(order: 6, name: 'سادسة ابتدائي')),
        ],
      );

      expect(
        rights.resolveStudyYearCreationRestriction(primary),
        [fourthGrade, fifthGrade],
      );
    });

    test('is not limited to study years for a recorder of the service', () {
      final rights = rightsOf(
        adminOn: [
          onPrimary(persons: true, studyYear: fourthGrade),
          onPrimary(servants: true),
        ],
      );

      expect(rights.resolveStudyYearCreationRestriction(primary), isNull);
    });
  });
}
