import 'dart:async';

import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/punch_window.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/auto_attendance_fields.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/auto_attendance_schedule_fields.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/edit_meeting_fields.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/punch_window_picker.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/weekday_picker.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../../entity_kit/presentation/screens/edit_object/edit_object_screen_harness.dart';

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
  const editSundaySchool = EditMeetingRoute(
    intent: UpdateMeeting(meeting: sundaySchool),
  );

  final editScheduleOfEveryone = EditMeetingRoute(
    intent: UpdateMeeting(
      meeting: sundaySchool.copyWith(
        autoAttendanceWeekday: DateTime.friday,
        autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
        autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 0),
        autoCommunionStartTime: const TimeOfDay(hour: 7, minute: 0),
        autoCommunionEndTime: const TimeOfDay(hour: 8, minute: 0),
        autoAttendanceRecordsServants: true,
      ),
    ),
  );

  late EditObjectScreenHarness harness;

  setUp(() {
    harness = EditObjectScreenHarness()
      ..currentUser = const User(
        uid: 'user-1',
        name: 'خادم',
        permissions: PermissionsSet.fromSet({
          UserPermission.readAllData,
          UserPermission.recordAllAttendance,
        }),
      )
      ..install();
  });
  tearDown(defaultTearDown);

  void signInAsRecorderOfServants() => harness
    ..currentUser = const User(
      uid: 'user-1',
      name: 'خادم',
      permissions: PermissionsSet.fromSet({
        UserPermission.readAllData,
        UserPermission.recordAllServantsAttendance,
      }),
    )
    ..install();

  Future<void> pickTime(
    WidgetTester tester,
    Key field,
    TimeOfDay Function(TimeOfDay suggested) choose,
  ) async {
    await tester.tap(find.byKey(field));
    await tester.pumpAndSettle();
    final picker = find.byType(TimePickerDialog);
    final suggested = tester.widget<TimePickerDialog>(picker).initialTime;
    Navigator.of(tester.element(picker)).pop(choose(suggested));
    await tester.pumpAndSettle();
  }

  testWidgets('a schedule chosen in the form is saved with the meeting', (
    tester,
  ) async {
    await harness.open(tester, editSundaySchool);

    await tester.tap(find.byKey(AutoAttendanceFieldsKeys.isEnabled));
    await tester.pumpAndSettle();
    final friday = find.byKey(
      WeekdayPickerKeys.chipFor(DateTime.friday),
    );
    await harness.scrollTo(tester, friday);
    await tester.tap(friday);
    await tester.pump();
    await harness.scrollTo(
      tester,
      find.byKey(PunchWindowPickerKeys.end),
    );
    await pickTime(
      tester,
      PunchWindowPickerKeys.start,
      (suggested) => suggested,
    );
    await harness.tapSave(tester);
    await tester.pumpAndSettle();
    expect(harness.meetingsDAO.updatedMeetings, isEmpty);

    await pickTime(
      tester,
      PunchWindowPickerKeys.end,
      (suggested) => suggested.replacing(hour: 22),
    );
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    final schedule =
        harness.meetingsDAO.updatedMeetings.single.autoAttendanceSchedule;
    expect(schedule?.weekday, DateTime.friday);
    expect(
      schedule?.attendanceWindow,
      const PunchWindow(
        start: TimeOfDay(hour: 10, minute: 0),
        end: TimeOfDay(hour: 22, minute: 0),
      ),
    );
  });

  testWidgets('a schedule that also records servants cannot be moved by a '
      'recorder of persons', (tester) async {
    await harness.open(tester, editScheduleOfEveryone);
    final monday = find.byKey(
      WeekdayPickerKeys.chipFor(DateTime.monday),
    );
    await harness.scrollTo(tester, monday);

    expect(tester.widget<ChoiceChip>(monday).onSelected, isNull);
    for (final window in [
      AutoAttendanceScheduleFieldsKeys.attendanceWindow,
      AutoAttendanceScheduleFieldsKeys.communionWindow,
    ]) {
      final start = find.descendant(
        of: find.byKey(window),
        matching: find.byKey(PunchWindowPickerKeys.start),
      );
      await harness.scrollTo(tester, start);
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsNothing);
    }
  });

  testWidgets('a schedule for servants alone that does not record them can be '
      'made to', (tester) async {
    signInAsRecorderOfServants();
    await harness.open(
      tester,
      EditMeetingRoute(
        intent: UpdateMeeting(
          meeting: sundaySchool.copyWith(
            audience: MeetingAudience.onlyServants,
            autoAttendanceWeekday: DateTime.friday,
            autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
            autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 0),
          ),
        ),
      ),
    );
    final recordsServants = find.byKey(
      AutoAttendanceScheduleFieldsKeys.recordsServants,
    );
    await harness.scrollTo(tester, recordsServants);

    await tester.tap(recordsServants);
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(
      harness.meetingsDAO.updatedMeetings.single.autoAttendanceRecordsServants,
      isTrue,
    );
  });

  testWidgets('the recording of servants cannot be switched during a save', (
    tester,
  ) async {
    harness
      ..currentUser = const User(
        uid: 'user-1',
        name: 'خادم',
        permissions: PermissionsSet.fromSet({
          UserPermission.readAllData,
          UserPermission.recordAllAttendance,
          UserPermission.recordAllServantsAttendance,
        }),
      )
      ..install();
    final save = Completer<void>();
    harness.meetingsDAO.saveGate = save;
    await harness.open(tester, editScheduleOfEveryone);
    final recordsServants = find.byKey(
      AutoAttendanceScheduleFieldsKeys.recordsServants,
    );
    await harness.scrollTo(tester, recordsServants);
    expect(
      tester.widget<SwitchListTile>(recordsServants).onChanged,
      isNotNull,
    );

    await harness.tapSave(tester);
    await tester.pump();
    expect(tester.widget<SwitchListTile>(recordsServants).onChanged, isNull);

    save.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('the schedule is offered only while automatic attendance is on', (
    tester,
  ) async {
    final attendanceWindow = find.byKey(
      AutoAttendanceScheduleFieldsKeys.attendanceWindow,
    );
    await harness.open(tester, editSundaySchool);
    expect(attendanceWindow, findsNothing);

    await tester.tap(find.byKey(AutoAttendanceFieldsKeys.isEnabled));
    await tester.pumpAndSettle();

    expect(attendanceWindow, findsOneWidget);
  });

  for (final (description, tile, refusal) in [
    (
      'the recording of servants',
      AutoAttendanceScheduleFieldsKeys.recordsServants,
      AutoAttendanceScheduleFieldsKeys.servantsRefusal,
    ),
    (
      'the recording of communion',
      AutoAttendanceScheduleFieldsKeys.recordsCommunion,
      AutoAttendanceScheduleFieldsKeys.communionRefusal,
    ),
    (
      'the whole schedule',
      AutoAttendanceFieldsKeys.isEnabled,
      AutoAttendanceFieldsKeys.scheduleRefusal,
    ),
  ]) {
    testWidgets('a recorder of persons cannot turn off $description where '
        'servants are recorded, and is told why', (tester) async {
      await harness.open(tester, editScheduleOfEveryone);
      await harness.scrollTo(tester, find.byKey(tile));
      expect(find.byKey(refusal), findsOneWidget);

      await tester.tap(find.byKey(tile));
      await harness.tapSave(tester);
      await tester.pumpAndSettle();

      expect(harness.meetingsDAO.updatedMeetings, isEmpty);
    });
  }

  testWidgets('a schedule for persons turned off by their recorder says it is '
      'removed once saved, and can be turned on again before', (tester) async {
    final removal = find.byKey(AutoAttendanceFieldsKeys.scheduleRemoval);
    await harness.open(
      tester,
      EditMeetingRoute(
        intent: UpdateMeeting(
          meeting: sundaySchool.copyWith(
            autoAttendanceWeekday: DateTime.friday,
            autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
            autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 0),
          ),
        ),
      ),
    );
    final isEnabled = find.byKey(AutoAttendanceFieldsKeys.isEnabled);
    await harness.scrollTo(tester, isEnabled);
    expect(find.byKey(AutoAttendanceFieldsKeys.scheduleRefusal), findsNothing);
    expect(removal, findsNothing);

    await tester.tap(isEnabled);
    await tester.pumpAndSettle();
    expect(removal, findsOneWidget);

    await tester.tap(isEnabled);
    await tester.pumpAndSettle();
    expect(removal, findsNothing);
  });

  testWidgets('a recorder of servants cannot turn on automatic attendance of '
      'a meeting that persons attend', (tester) async {
    signInAsRecorderOfServants();
    await harness.open(tester, editSundaySchool);

    await tester.tap(find.byKey(AutoAttendanceFieldsKeys.isEnabled));
    await tester.pumpAndSettle();

    expect(
      find.byKey(AutoAttendanceScheduleFieldsKeys.attendanceWindow),
      findsNothing,
    );
  });

  testWidgets('a recorder of persons cannot turn on the recording of servants '
      'or communion where servants attend', (tester) async {
    await harness.open(tester, editSundaySchool);
    await tester.tap(find.byKey(AutoAttendanceFieldsKeys.isEnabled));
    await tester.pumpAndSettle();

    for (final tile in [
      AutoAttendanceScheduleFieldsKeys.recordsCommunion,
      AutoAttendanceScheduleFieldsKeys.recordsServants,
    ]) {
      await harness.scrollTo(tester, find.byKey(tile));
      await tester.tap(find.byKey(tile));
      await tester.pumpAndSettle();
    }

    expect(
      find.byKey(AutoAttendanceScheduleFieldsKeys.communionWindow),
      findsNothing,
    );
    expect(
      tester
          .widget<SwitchListTile>(
            find.byKey(AutoAttendanceScheduleFieldsKeys.recordsServants),
          )
          .value,
      isFalse,
    );
  });

  testWidgets('a meeting of servants cannot be opened to persons by a recorder '
      'of servants', (tester) async {
    signInAsRecorderOfServants();
    await harness.open(
      tester,
      EditMeetingRoute(
        intent: UpdateMeeting(
          meeting: sundaySchool.copyWith(
            audience: MeetingAudience.onlyServants,
          ),
        ),
      ),
    );

    final audience = find.byKey(EditMeetingFieldsKeys.audience);
    await tester.ensureVisible(audience);
    await tester.tap(audience);
    await tester.pumpAndSettle();

    final everyone = tester
        .widgetList<DropdownMenuItem<MeetingAudience>>(
          find.byType(DropdownMenuItem<MeetingAudience>),
        )
        .firstWhere(
          (option) => option.value == MeetingAudience.personsAndServants,
        );
    expect(everyone.enabled, isFalse);
  });

  testWidgets('saving an empty schedule from the bottom of the form shows its '
      'first missing answer', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 480)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await harness.open(tester, editSundaySchool);
    final isEnabled = find.byKey(AutoAttendanceFieldsKeys.isEnabled);
    await tester.ensureVisible(isEnabled);
    await tester.tap(isEnabled);
    await tester.pumpAndSettle();
    final friday = find.byKey(
      WeekdayPickerKeys.chipFor(DateTime.friday),
    );
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(friday.hitTestable(), findsNothing);

    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(friday.hitTestable(), findsOneWidget);
  });
}
