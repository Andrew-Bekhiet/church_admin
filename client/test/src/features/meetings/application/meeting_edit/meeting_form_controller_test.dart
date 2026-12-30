import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/application/meeting_edit/meeting_form_controller.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_error.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_rights.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_study_years_dao.dart';

void main() {
  const primary = Service(
    id: 'primary',
    name: 'خدمة ابتدائي',
    color: Color(0xFFB38A58),
  );
  const sundaySchool = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
    service: primary,
    serviceId: 'primary',
  );
  final fourthGrade = StudyYear(order: 4, name: 'رابعة ابتدائي');
  final fifthGrade = StudyYear(order: 5, name: 'خامسة ابتدائي');

  AdminOnData createPersonAttendanceAssignment(
    StudyYear studyYear,
    Gender gender,
  ) => AdminOnData(
    permissionId: 'assignment-${studyYear.order}',
    service: primary,
    serviceStudyYearData: studyYear,
    serviceGender: gender,
    serviceAllowRecordAttendance: true,
  );

  AdminOnData createServantAttendanceAssignment(
    StudyYear studyYear,
    Gender gender,
  ) => AdminOnData(
    permissionId: 'servants-assignment-${studyYear.order}',
    service: primary,
    serviceStudyYearData: studyYear,
    serviceGender: gender,
    serviceAllowRecordServantsAttendance: true,
  );

  late FakeStudyYearsDAO studyYears;

  setUp(() => studyYears = FakeStudyYearsDAO());

  MeetingFormController createFormFor(
    MeetingEditIntent intent, {
    Set<UserPermission> permissions = const {},
    List<AdminOnData> adminOn = const [],
  }) {
    final form = MeetingFormController(
      intent: intent,
      rights: MeetingEditRights.of(
        User(
          uid: 'user-1',
          name: 'خادم',
          permissions: PermissionsSet.fromSet(permissions),
          adminOn: adminOn,
        ),
      ),
      studyYearsDAO: studyYears,
    );
    addTearDown(form.dispose);

    return form;
  }

  const recordsEveryone = {
    UserPermission.readAllData,
    UserPermission.recordAllAttendance,
    UserPermission.recordAllServantsAttendance,
  };
  const createInPrimary = CreateMeetingInService(service: primary);

  group('a new meeting', () {
    test('starts for everyone, in the colour of its service', () {
      final form = createFormFor(createInPrimary, permissions: recordsEveryone);

      expect(
        form.toMeeting(),
        isA<Meeting>()
            .having(
              (m) => m.audience,
              'audience',
              MeetingAudience.personsAndServants,
            )
            .having((m) => m.color, 'color', primary.color)
            .having((m) => m.serviceId, 'serviceId', primary.id),
      );
    });

    test('is not saved without a name', () async {
      final form = createFormFor(createInPrimary, permissions: recordsEveryone);
      form.name.setValue('  ');

      expect(await form.validate(), isFalse);
      expect(form.name.value.error, MeetingEditError.nameRequired);
    });

    test('carries the study year and gender chosen for it', () {
      final form = createFormFor(createInPrimary, permissions: recordsEveryone);
      form.studyYear.setValue(fourthGrade);
      form.gender.setValue(Gender.female);

      final meeting = form.toMeeting();

      expect(
        (meeting.studyYear, meeting.serviceStudyYear, meeting.serviceGender),
        (fourthGrade, fourthGrade.order, Gender.female),
      );
    });
  });

  Future<List<StudyYear>> readOfferedStudyYears(
    MeetingFormController form,
  ) async {
    final offered = form.studyYearsMatching(Stream.value(null));
    addTearDown(offered.dispose);

    return offered.filteredObjectsStream.first;
  }

  test('a new meeting asks only for the study years of its service', () async {
    final ofPrimary = CreateMeetingInService(
      service: primary.copyWith(
        studyYearFrom: StudyYear(order: 1, name: 'أولى ابتدائي'),
        studyYearTo: StudyYear(order: 6, name: 'سادسة ابتدائي'),
      ),
    );
    final form = createFormFor(ofPrimary, permissions: recordsEveryone);

    addTearDown(form.studyYearsMatching(Stream.value(null)).dispose);

    final filters = await studyYears.requestedFilters!.first;
    expect(
      [for (final filter in filters) filter.queryToJson()],
      [
        {
          'order': {'_gte': 1},
        },
        {
          'order': {'_lte': 6},
        },
      ],
    );
  });

  group('a new meeting by a servant of one study year and gender', () {
    MeetingFormController createForm() => createFormFor(
      createInPrimary,
      adminOn: [createPersonAttendanceAssignment(fourthGrade, Gender.male)],
    );

    test('starts with that year and gender', () {
      final meeting = createForm().toMeeting();

      expect(
        (meeting.studyYear, meeting.serviceGender),
        (fourthGrade, Gender.male),
      );
    });

    test('offers no gender they do not serve', () {
      expect(Gender.values.where(createForm().mayChooseGender), [Gender.male]);
    });

    test('offers no audience of servants alone', () {
      expect(MeetingAudience.values.where(createForm().mayChooseAudience), [
        MeetingAudience.onlyPersons,
        MeetingAudience.personsAndServants,
      ]);
    });
  });

  group('a new meeting by a servant of two study years', () {
    MeetingFormController createForm() => createFormFor(
      createInPrimary,
      adminOn: [
        createPersonAttendanceAssignment(fourthGrade, Gender.male),
        createPersonAttendanceAssignment(fifthGrade, Gender.female),
      ],
    );

    test('offers only the study years they serve', () async {
      studyYears.studyYears = [
        StudyYear(order: 3, name: 'ثالثة ابتدائي'),
        fourthGrade,
        fifthGrade,
      ];

      expect(await readOfferedStudyYears(createForm()), [
        fourthGrade,
        fifthGrade,
      ]);
    });

    test('is not saved before one of them is chosen', () async {
      final undecided = createForm();
      undecided.name.setValue('اجتماع');

      expect(await undecided.validate(), isFalse);
      expect(
        undecided.studyYear.value.error,
        MeetingEditError.studyYearRequired,
      );
    });

    test('takes the gender they serve in the year they choose', () {
      final chosen = createForm();
      chosen.studyYear.setValue(fourthGrade);
      chosen.studyYear.setValue(fifthGrade);

      expect(chosen.gender.fieldValue, Gender.female);
    });
  });

  group('a new meeting by a servant of everyone in one study year and only '
      'boys in another', () {
    MeetingFormController createForm() => createFormFor(
      createInPrimary,
      adminOn: [
        createPersonAttendanceAssignment(fourthGrade, Gender.any),
        createPersonAttendanceAssignment(fifthGrade, Gender.male),
      ],
    );

    test('is for everyone again after the year of the boys was chosen by '
        'mistake', () {
      final corrected = createForm();
      corrected.studyYear.setValue(fourthGrade);

      corrected.studyYear.setValue(fifthGrade);
      expect(corrected.toMeeting().serviceGender, Gender.male);
      corrected.studyYear.setValue(fourthGrade);

      expect(corrected.toMeeting().serviceGender, Gender.any);
    });

    test('keeps the gender the servant chose when the year changes', () {
      final decided = createForm();
      decided.studyYear.setValue(fifthGrade);
      decided.studyYear.setValue(fourthGrade);
      decided.gender.setValue(Gender.male);

      decided.studyYear.setValue(fifthGrade);
      decided.studyYear.setValue(fourthGrade);

      expect(decided.toMeeting().serviceGender, Gender.male);
    });
  });

  test('a new meeting takes an audience its servant records among the gender '
      'they choose', () {
    final form = createFormFor(
      createInPrimary,
      adminOn: [
        createPersonAttendanceAssignment(fourthGrade, Gender.male),
        createServantAttendanceAssignment(fourthGrade, Gender.female),
      ],
    );
    form.gender.setValue(Gender.male);
    form.audience.setValue(MeetingAudience.onlyPersons);

    form.gender.setValue(Gender.female);

    expect(
      form.toMeeting().audience,
      isNot(MeetingAudience.onlyPersons),
    );
  });

  group('an existing meeting', () {
    const editing = UpdateMeeting(meeting: sundaySchool);

    test('is unchanged by a form nobody edited', () {
      final form = createFormFor(editing, permissions: recordsEveryone);

      expect(form.toMeeting(), sundaySchool);
      expect(form.wasModified, isFalse);
    });

    for (final (description, audience, recordsServants) in const [
      (
        'for servants alone that does not record them',
        MeetingAudience.onlyServants,
        false,
      ),
      (
        'for persons alone whose servants setting was left on',
        MeetingAudience.onlyPersons,
        true,
      ),
    ]) {
      test('keeps a schedule $description when only its name is edited', () {
        final scheduled = sundaySchool.copyWith(
          audience: audience,
          autoAttendanceWeekday: DateTime.friday,
          autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
          autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 0),
          autoAttendanceRecordsServants: recordsServants,
        );
        final form = createFormFor(
          UpdateMeeting(meeting: scheduled),
          permissions: recordsEveryone,
        );

        form.name.setValue('اجتماع الجمعة');

        expect(form.toMeeting(), scheduled.copyWith(name: 'اجتماع الجمعة'));
      });
    }

    test('changed to servants alone records them from fingerprints', () {
      final form = createFormFor(
        UpdateMeeting(
          meeting: sundaySchool.copyWith(
            autoAttendanceWeekday: DateTime.friday,
            autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
            autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 0),
          ),
        ),
        permissions: recordsEveryone,
      );

      form.audience.setValue(MeetingAudience.onlyServants);

      expect(form.toMeeting().autoAttendanceRecordsServants, isTrue);
    });

    test('takes the edited name, audience, colour and communion setting', () {
      final form = createFormFor(editing, permissions: recordsEveryone);
      form.name.setValue(' اجتماع الجمعة ');
      form.audience.setValue(MeetingAudience.onlyServants);
      form.color.setValue(Colors.teal);
      form.showsCommunionCheckbox.setValue(false);

      expect(
        form.toMeeting(),
        sundaySchool.copyWith(
          name: 'اجتماع الجمعة',
          audience: MeetingAudience.onlyServants,
          color: Colors.teal,
          showKodasCheckbox: false,
        ),
      );
    });

    test('does not offer an audience its editor may not record', () {
      final form = createFormFor(
        editing,
        permissions: {
          UserPermission.readAllData,
          UserPermission.recordAllAttendance,
        },
      );

      expect(form.mayChooseAudience(MeetingAudience.onlyServants), isFalse);
    });

    test('has no study year or gender to choose', () {
      final form = createFormFor(editing, permissions: recordsEveryone);

      expect(form.serviceOfNewMeeting, isNull);
    });
  });
}
