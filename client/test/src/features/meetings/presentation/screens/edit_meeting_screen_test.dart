import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../../data_entry/presentation/screens/edit_object/edit_object_screen_harness.dart';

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
  const createInPrimary = EditMeetingRoute(
    intent: CreateMeetingInService(service: primary),
  );
  const editSundaySchool = EditMeetingRoute(
    intent: UpdateMeeting(meeting: sundaySchool),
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

  Future<void> confirmTime(WidgetTester tester) async {
    final localizations = MaterialLocalizations.of(
      tester.element(find.byType(TimePickerDialog)),
    );
    await tester.tap(find.text(localizations.okButtonLabel));
    await tester.pumpAndSettle();
  }

  Future<void> pickSuggestedTime(WidgetTester tester, Key time) async {
    await tester.tap(find.byKey(time));
    await tester.pumpAndSettle();
    await confirmTime(tester);
  }

  Future<void> pickLaterTime(WidgetTester tester, Key time) async {
    await tester.tap(find.byKey(time));
    await tester.pumpAndSettle();
    final localizations = MaterialLocalizations.of(
      tester.element(find.byType(TimePickerDialog)),
    );
    await tester.tap(find.text(localizations.postMeridiemAbbreviation));
    await tester.pumpAndSettle();
    await confirmTime(tester);
  }

  testWidgets('a new meeting opens its own page once saved', (tester) async {
    await harness.open(tester, createInPrimary);

    await tester.enterText(find.byKey(EditMeetingFieldsKeys.name), 'اجتماع');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    final created = harness.meetingsDAO.createdMeetings.single;
    expect(harness.routeStack, [
      const HomeScreenRoute(),
      ViewMeetingRoute(id: created.id, meeting: created),
    ]);
  });

  testWidgets('saving an edited meeting returns to the page below', (
    tester,
  ) async {
    await harness.open(tester, editSundaySchool, withPageBelow: true);

    await tester.enterText(find.byKey(EditMeetingFieldsKeys.name), 'اجتماع');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(harness.meetingsDAO.updatedMeetings.single.name, 'اجتماع');
    expect(harness.routeStack.last, const SettingsRoute());
  });

  testWidgets('a meeting without a name is not saved and stays open', (
    tester,
  ) async {
    await harness.open(tester, createInPrimary);

    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(harness.meetingsDAO.createdMeetings, isEmpty);
    expect(harness.routeStack.last, createInPrimary);
  });

  testWidgets('a failed save is explained and keeps the form open', (
    tester,
  ) async {
    harness.meetingsDAO.updatesFindNothing = true;
    await harness.open(tester, editSundaySchool);

    await tester.enterText(find.byKey(EditMeetingFieldsKeys.name), 'اجتماع');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(find.byType(CAErrorDialog), findsOneWidget);
    expect(harness.routeStack.last, editSundaySchool);
  });

  testWidgets('leaving with unsaved changes asks before discarding them', (
    tester,
  ) async {
    await harness.open(tester, editSundaySchool);
    await tester.enterText(find.byKey(EditMeetingFieldsKeys.name), 'اجتماع');

    await harness.pressBack(tester);
    expect(harness.routeStack.last, editSundaySchool);

    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pumpAndSettle();
    expect(harness.routeStack.last, const HomeScreenRoute());
  });

  testWidgets('a schedule chosen in the form is saved with the meeting', (
    tester,
  ) async {
    await harness.open(tester, editSundaySchool);

    await tester.tap(find.byKey(AutoAttendanceFieldsKeys.isEnabled));
    await tester.pumpAndSettle();
    final friday = find.byKey(
      AdvancedWeekdayFieldKeys.chipFor(DateTime.friday),
    );
    await harness.scrollTo(tester, friday);
    await tester.tap(friday);
    await tester.pump();
    await harness.scrollTo(
      tester,
      find.byKey(AdvancedPunchWindowFieldKeys.end),
    );
    await pickSuggestedTime(tester, AdvancedPunchWindowFieldKeys.start);
    await harness.tapSave(tester);
    await tester.pumpAndSettle();
    expect(harness.meetingsDAO.updatedMeetings, isEmpty);

    await pickLaterTime(tester, AdvancedPunchWindowFieldKeys.end);
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    final schedule =
        harness.meetingsDAO.updatedMeetings.single.autoAttendanceSchedule;
    expect(schedule?.weekday, DateTime.friday);
    expect(schedule?.attendanceWindow.endsAfterItStarts, isTrue);
  });

  testWidgets('a schedule that also records servants cannot be moved by a '
      'recorder of persons', (tester) async {
    await harness.open(
      tester,
      EditMeetingRoute(
        intent: UpdateMeeting(
          meeting: sundaySchool.copyWith(
            autoAttendanceWeekday: DateTime.friday,
            autoAttendanceStartTime: const TimeOfDay(hour: 9, minute: 0),
            autoAttendanceEndTime: const TimeOfDay(hour: 11, minute: 0),
            autoAttendanceRecordsServants: true,
          ),
        ),
      ),
    );
    final monday = find.byKey(
      AdvancedWeekdayFieldKeys.chipFor(DateTime.monday),
    );
    await harness.scrollTo(tester, monday);

    expect(tester.widget<ChoiceChip>(monday).onSelected, isNull);
    await tester.tap(find.byKey(AdvancedPunchWindowFieldKeys.start));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsNothing);
  });

  testWidgets('a schedule for servants alone that does not record them can be '
      'made to', (tester) async {
    harness
      ..currentUser = const User(
        uid: 'user-1',
        name: 'خادم',
        permissions: PermissionsSet.fromSet({
          UserPermission.readAllData,
          UserPermission.recordAllServantsAttendance,
        }),
      )
      ..install();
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

  testWidgets('the edited color and communion setting are saved', (
    tester,
  ) async {
    final colored = sundaySchool.copyWith(color: const Color(0xFFB38A58));
    await harness.open(
      tester,
      EditMeetingRoute(intent: UpdateMeeting(meeting: colored)),
    );

    await tester.tap(
      find.descendant(
        of: find.byKey(EditMeetingFieldsKeys.color),
        matching: find.byType(IconButton),
      ),
    );
    await tester.tap(find.byKey(EditMeetingFieldsKeys.showsCommunionCheckbox));
    await tester.pump();
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(harness.meetingsDAO.updatedMeetings, [
      colored.copyWith(color: null, showKodasCheckbox: false),
    ]);
  });

  testWidgets('a recorder of persons cannot choose a meeting of servants', (
    tester,
  ) async {
    await harness.open(tester, editSundaySchool);

    await tester.tap(find.byKey(EditMeetingFieldsKeys.audience));
    await tester.pumpAndSettle();

    expect(
      {
        for (final item in tester.widgetList<DropdownMenuItem<MeetingAudience>>(
          find.byType(DropdownMenuItem<MeetingAudience>),
        ))
          item.value: item.enabled,
      },
      {
        MeetingAudience.onlyPersons: true,
        MeetingAudience.onlyServants: false,
        MeetingAudience.personsAndServants: true,
      },
    );
  });

  testWidgets('a servant of the boys cannot choose a meeting of girls', (
    tester,
  ) async {
    harness
      ..currentUser = const User(
        uid: 'user-1',
        name: 'خادم',
        adminOn: [
          AdminOnData(
            permissionId: 'assignment-1',
            service: primary,
            serviceGender: Gender.male,
            serviceAllowRecordAttendance: true,
          ),
        ],
      )
      ..install();
    await harness.open(tester, createInPrimary);

    expect(
      {
        for (final option in tester.widgetList<Radio<Gender>>(
          find.descendant(
            of: find.byKey(EditMeetingFieldsKeys.gender),
            matching: find.byType(Radio<Gender>),
          ),
        ))
          option.value: option.enabled,
      },
      {Gender.any: false, Gender.male: true, Gender.female: false},
    );
  });

  testWidgets('study year and gender are offered for a new meeting of a '
      'service', (tester) async {
    await harness.open(tester, createInPrimary);

    expect(find.byKey(EditMeetingFieldsKeys.studyYear), findsOneWidget);
    expect(find.byKey(EditMeetingFieldsKeys.gender), findsOneWidget);
  });

  testWidgets('study year and gender are not offered for an existing meeting', (
    tester,
  ) async {
    await harness.open(tester, editSundaySchool);

    expect(find.byKey(EditMeetingFieldsKeys.name), findsOneWidget);
    expect(find.byKey(EditMeetingFieldsKeys.studyYear), findsNothing);
    expect(find.byKey(EditMeetingFieldsKeys.gender), findsNothing);
  });
}
