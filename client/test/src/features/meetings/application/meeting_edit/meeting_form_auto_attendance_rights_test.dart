import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_study_years_dao.dart';

void main() {
  const primary = Service(id: 'primary', name: 'خدمة ابتدائي');
  const sundaySchool = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
    service: primary,
    serviceId: 'primary',
  );
  final recordsEveryone = sundaySchool.copyWith(
    autoAttendanceWeekday: DateTime.friday,
    autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
    autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 0),
    autoCommunionStartTime: const TimeOfDay(hour: 7, minute: 0),
    autoCommunionEndTime: const TimeOfDay(hour: 8, minute: 0),
    autoAttendanceRecordsServants: true,
  );
  const editing = UpdateMeeting(meeting: sundaySchool);

  MeetingFormController formFor(
    MeetingEditIntent intent, {
    required Set<UserPermission> permissions,
  }) {
    final form = MeetingFormController(
      intent: intent,
      rights: MeetingEditRights.of(
        User(
          uid: 'user-1',
          name: 'خادم',
          permissions: PermissionsSet.fromSet(permissions),
        ),
      ),
      studyYearsDAO: FakeStudyYearsDAO(),
    );
    addTearDown(form.dispose);

    return form;
  }

  test(
    'a meeting may be scheduled only by someone who records its persons',
    () {
      bool mayTurnOnAutoAttendance(UserPermission permission) => formFor(
        editing,
        permissions: {UserPermission.readAllData, permission},
      ).mayTurnOnAutoAttendance;

      expect(
        [
          mayTurnOnAutoAttendance(UserPermission.recordAllAttendance),
          mayTurnOnAutoAttendance(UserPermission.recordAllServantsAttendance),
        ],
        [true, false],
      );
    },
  );

  test('a meeting may record servants from fingerprints only by someone who records '
      'them', () {
    final form = formFor(
      editing,
      permissions: {
        UserPermission.readAllData,
        UserPermission.recordAllAttendance,
      },
    );

    expect(form.mayRecordServantsFromPunches, isFalse);
  });

  group('a meeting whose schedule records everyone, for a recorder of persons', () {
    MeetingFormController formForRecorderOfPersons() => formFor(
      UpdateMeeting(
        meeting: recordsEveryone,
      ),
      permissions: {
        UserPermission.readAllData,
        UserPermission.recordAllAttendance,
      },
    );

    (bool weekday, bool attendance, bool communion) movable(
      MeetingFormController form,
    ) => (
      form.mayMoveWeekday,
      form.mayMoveAttendanceWindow,
      form.mayMoveCommunionWindow,
    );

    test('keeps its times where they are', () {
      expect(movable(formForRecorderOfPersons()), (false, false, false));
    });

    test('lets its attendance window move once servants are left out', () {
      final form = formForRecorderOfPersons();
      form.autoAttendance.recordsServants.setValue(false);

      expect(movable(form), (false, true, false));
    });

    test('lets its day move once servants and communion are left out', () {
      final form = formForRecorderOfPersons();
      form.autoAttendance
        ..recordsServants.setValue(false)
        ..recordsCommunion.setValue(false);

      expect(movable(form).$1, isTrue);
    });

    test(
      'a meeting may record servants and communion again until something moves',
      () {
        final form = formForRecorderOfPersons();
        form.autoAttendance
          ..recordsServants.setValue(false)
          ..recordsCommunion.setValue(false);
        (bool, bool) mayRecordAgain() => (
          form.mayRecordServantsFromPunches,
          form.mayRecordCommunionFromPunches,
        );
        expect(mayRecordAgain(), (true, true));

        form.autoAttendance.weekday.setValue(DateTime.monday);

        expect(mayRecordAgain(), (false, false));
      },
    );

    test('a meeting may be turned on again after being turned off unsaved', () {
      final form = formForRecorderOfPersons();
      form.isAutoAttendanceEnabled.setValue(false);

      expect(form.mayTurnOnAutoAttendance, isTrue);
    });
  });

  test('a meeting may record communion from fingerprints only by someone who records '
      'all who attend', () {
    bool mayRecordCommunion(MeetingAudience audience) => formFor(
      UpdateMeeting(meeting: sundaySchool.copyWith(audience: audience)),
      permissions: {
        UserPermission.readAllData,
        UserPermission.recordAllAttendance,
      },
    ).mayRecordCommunionFromPunches;

    expect(
      [
        mayRecordCommunion(MeetingAudience.onlyPersons),
        mayRecordCommunion(MeetingAudience.personsAndServants),
      ],
      [true, false],
    );
  });

  test('a new meeting of servants may not be for persons too once it is '
      'scheduled by someone who records only servants', () {
    final form = formFor(
      const CreateMeetingInService(service: primary),
      permissions: {
        UserPermission.readAllData,
        UserPermission.recordAllServantsAttendance,
      },
    );
    form.audience.setValue(MeetingAudience.onlyServants);
    expect(
      form.mayChooseAudience(MeetingAudience.personsAndServants),
      isTrue,
    );

    form.isAutoAttendanceEnabled.setValue(true);

    expect(
      form.mayChooseAudience(MeetingAudience.personsAndServants),
      isFalse,
    );
  });

  group('what is turned off is reported as lost for good', () {
    const mayRecordPersons = {
      UserPermission.readAllData,
      UserPermission.recordAllAttendance,
    };
    const mayRecordServants = {
      UserPermission.readAllData,
      UserPermission.recordAllServantsAttendance,
    };
    final recordsPersons = sundaySchool.copyWith(
      autoAttendanceWeekday: DateTime.friday,
      autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
      autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 0),
    );

    for (final (recorder, permissions, servants, communion, schedule) in [
      ('persons', mayRecordPersons, true, true, true),
      ('servants', mayRecordServants, false, true, true),
      (
        'everyone',
        {...mayRecordPersons, ...mayRecordServants},
        false,
        false,
        false,
      ),
    ]) {
      MeetingFormController form() => formFor(
        UpdateMeeting(meeting: recordsEveryone),
        permissions: permissions,
      );

      test('never while it is on, to a recorder of $recorder', () {
        final untouched = form();

        expect(
          (
            untouched.losesServantsForGood,
            untouched.losesCommunionForGood,
            untouched.losesScheduleForGood,
          ),
          (false, false, false),
        );
      });

      test('${servants ? 'when' : 'never when'} it is the recording of '
          'servants, to a recorder of $recorder', () {
        final edited = form()..autoAttendance.recordsServants.setValue(false);

        expect(edited.losesServantsForGood, servants);
        expect(edited.losesAutoAttendanceForGood, servants);
      });

      test('${communion ? 'when' : 'never when'} it is the recording of '
          'communion, to a recorder of $recorder', () {
        final edited = form()..autoAttendance.recordsCommunion.setValue(false);

        expect(edited.losesCommunionForGood, communion);
        expect(edited.losesAutoAttendanceForGood, communion);
      });

      test('${schedule ? 'when' : 'never when'} it is a schedule that records '
          'everyone, to a recorder of $recorder', () {
        final edited = form()..isAutoAttendanceEnabled.setValue(false);

        expect(edited.losesScheduleForGood, schedule);
      });
    }

    test('never when it is a schedule that records persons, to a recorder of '
        'persons', () {
      final form = formFor(
        UpdateMeeting(meeting: recordsPersons),
        permissions: mayRecordPersons,
      )..isAutoAttendanceEnabled.setValue(false);

      expect(form.losesScheduleForGood, isFalse);
    });

    test('never when it is the communion of a meeting narrowed to persons, to '
        'a recorder of persons', () {
      final form = formFor(
        UpdateMeeting(meeting: recordsEveryone),
        permissions: mayRecordPersons,
      );
      form.audience.setValue(MeetingAudience.onlyPersons);
      form.autoAttendance.recordsCommunion.setValue(false);

      expect(form.losesCommunionForGood, isFalse);
    });
  });
}
