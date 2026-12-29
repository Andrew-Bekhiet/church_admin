import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_rights.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';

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
