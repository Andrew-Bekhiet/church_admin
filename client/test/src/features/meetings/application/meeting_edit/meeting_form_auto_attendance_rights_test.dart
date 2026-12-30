import 'package:church_admin/src/features/meetings/application/meeting_edit/meeting_form_controller.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_rights.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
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

  group(
    'a meeting whose schedule records everyone, for a recorder of persons',
    () {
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
    },
  );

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

  group('turning off', () {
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

    (bool schedule, bool servants, bool communion) mayTurnOff(
      MeetingFormController form,
    ) => (
      form.mayTurnOffAutoAttendance,
      form.mayStopRecordingServantsFromPunches,
      form.mayStopRecordingCommunionFromPunches,
    );

    for (final (recorder, permissions, schedule, servants, communion) in [
      ('persons', mayRecordPersons, false, false, false),
      ('servants', mayRecordServants, false, true, false),
      (
        'both',
        {...mayRecordPersons, ...mayRecordServants},
        true,
        true,
        true,
      ),
    ]) {
      test('a schedule that records everyone, its servants or its communion '
          'needs the right to record whoever that records: $recorder', () {
        final form = formFor(
          UpdateMeeting(meeting: recordsEveryone),
          permissions: permissions,
        );

        expect(mayTurnOff(form), (schedule, servants, communion));
      });
    }

    for (final (recorder, permissions, isAllowed) in [
      ('persons', mayRecordPersons, true),
      ('servants', mayRecordServants, false),
    ]) {
      test('a schedule that records persons alone is ${isAllowed ? '' : 'not '}'
          'open to a recorder of $recorder', () {
        final form = formFor(
          UpdateMeeting(meeting: recordsPersons),
          permissions: permissions,
        );

        expect(form.mayTurnOffAutoAttendance, isAllowed);
      });
    }

    test('a schedule turned on but not saved yet is always possible', () {
      final form = formFor(editing, permissions: mayRecordPersons);
      form.isAutoAttendanceEnabled.setValue(true);

      expect(form.mayTurnOffAutoAttendance, isTrue);
    });

    test('a schedule can be taken back before saving', () {
      final form = formFor(
        UpdateMeeting(meeting: recordsPersons),
        permissions: mayRecordPersons,
      );
      form.isAutoAttendanceEnabled.setValue(false);

      expect(form.mayTurnOnAutoAttendance, isTrue);
    });

    test('the recording of servants can be taken back before saving', () {
      final form = formFor(
        UpdateMeeting(meeting: recordsEveryone),
        permissions: mayRecordServants,
      );
      form.autoAttendance.recordsServants.setValue(false);

      expect(form.mayRecordServantsFromPunches, isTrue);
    });
  });
}
