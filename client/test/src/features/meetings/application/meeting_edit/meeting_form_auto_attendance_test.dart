import 'package:church_admin/src/features/meetings/application/meeting_edit/meeting_form_controller.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_error.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_rights.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_study_years_dao.dart';

void main() {
  const unscheduled = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
    serviceId: 'primary',
  );
  const scheduled = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
    serviceId: 'primary',
    autoAttendanceWeekday: DateTime.friday,
    autoAttendanceStartTime: TimeOfDay(hour: 9, minute: 0),
    autoAttendanceEndTime: TimeOfDay(hour: 11, minute: 0),
  );

  MeetingFormController formOf(Meeting meeting) {
    final form = MeetingFormController(
      intent: UpdateMeeting(meeting: meeting),
      rights: MeetingEditRights.of(
        const User(
          uid: 'user-1',
          name: 'خادم',
          permissions: PermissionsSet.fromSet({
            UserPermission.readAllData,
            UserPermission.recordAllAttendance,
          }),
        ),
      ),
      studyYearsDAO: FakeStudyYearsDAO(),
    );
    addTearDown(form.dispose);

    return form;
  }

  test(
    'automatic attendance needs a weekday and times only while it is on',
    () async {
      final form = formOf(unscheduled);
      expect(await form.validate(), isTrue);

      form.isAutoAttendanceEnabled.setValue(true);

      expect(await form.validate(), isFalse);
    },
  );

  test(
    'automatic attendance drops its saved schedule when turned off',
    () async {
      final form = formOf(scheduled);

      form.isAutoAttendanceEnabled.setValue(false);

      expect(await form.validate(), isTrue);
      expect(form.removesSavedSchedule, isTrue);
      expect(form.toMeeting(), scheduled.withAutoAttendanceSchedule(null));
    },
  );

  test(
    'automatic attendance has its saved schedule back when turned on again',
    () {
      final form = formOf(scheduled);

      form.isAutoAttendanceEnabled
        ..setValue(false)
        ..setValue(true);

      expect(form.toMeeting(), scheduled);
    },
  );

  test('automatic attendance leaves nothing to discard once it is turned off '
      'unsaved', () {
    final form = formOf(unscheduled);
    form.isAutoAttendanceEnabled.setValue(true);
    form.autoAttendance.weekday.setValue(DateTime.friday);
    expect(form.wasModified, isTrue);

    form.isAutoAttendanceEnabled.setValue(false);

    expect(form.wasModified, isFalse);
  });

  test(
    'automatic attendance comes back without the errors it was turned off with',
    () async {
      final form = formOf(unscheduled);
      final weekday = form.autoAttendance.weekday;
      form.isAutoAttendanceEnabled.setValue(true);
      await form.validate();
      expect(weekday.value.error, MeetingEditError.weekdayRequired);

      form.isAutoAttendanceEnabled
        ..setValue(false)
        ..setValue(true);

      expect(weekday.value.error, isNull);
    },
  );
}
