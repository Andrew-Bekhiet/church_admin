import 'dart:async';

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
      AdvancedWeekdayFieldKeys.chipFor(DateTime.monday),
    );
    await harness.scrollTo(tester, monday);

    expect(tester.widget<ChoiceChip>(monday).onSelected, isNull);
    for (final window in [
      AutoAttendanceScheduleFieldsKeys.attendanceWindow,
      AutoAttendanceScheduleFieldsKeys.communionWindow,
    ]) {
      final start = find.descendant(
        of: find.byKey(window),
        matching: find.byKey(AdvancedPunchWindowFieldKeys.start),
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
    final save = harness.meetingsDAO.saveGate = Completer();
    await harness.open(tester, editScheduleOfEveryone);
    final recordsServants = find.byKey(
      AutoAttendanceScheduleFieldsKeys.recordsServants,
    );
    await harness.scrollTo(tester, recordsServants);
    bool canBeSwitched() =>
        tester.widget<SwitchListTile>(recordsServants).onChanged != null;
    expect(canBeSwitched(), isTrue);

    await harness.tapSave(tester);
    await tester.pump();
    expect(canBeSwitched(), isFalse);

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

  for (final (description, tile, warning) in [
    (
      'the recording of servants',
      AutoAttendanceScheduleFieldsKeys.recordsServants,
      AutoAttendanceScheduleFieldsKeys.servantsLostForGood,
    ),
    (
      'the recording of communion',
      AutoAttendanceScheduleFieldsKeys.recordsCommunion,
      AutoAttendanceScheduleFieldsKeys.communionLostForGood,
    ),
    (
      'the whole schedule',
      AutoAttendanceFieldsKeys.isEnabled,
      AutoAttendanceFieldsKeys.scheduleLostForGood,
    ),
  ]) {
    testWidgets('turning off $description warns a recorder of persons that it '
        'cannot come back once saved', (tester) async {
      await harness.open(tester, editScheduleOfEveryone);
      await harness.scrollTo(tester, find.byKey(tile));
      expect(find.byKey(warning), findsNothing);

      await tester.tap(find.byKey(tile));
      await tester.pumpAndSettle();

      expect(find.byKey(warning), findsOneWidget);
    });
  }

  testWidgets('turning off a schedule says it is removed once saved', (
    tester,
  ) async {
    final removal = find.byKey(AutoAttendanceFieldsKeys.scheduleRemoval);
    await harness.open(tester, editScheduleOfEveryone);
    expect(removal, findsNothing);
    final isEnabled = find.byKey(AutoAttendanceFieldsKeys.isEnabled);
    await harness.scrollTo(tester, isEnabled);

    await tester.tap(isEnabled);
    await tester.pumpAndSettle();

    expect(removal, findsOneWidget);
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

  testWidgets('a scheduled meeting of servants cannot be opened to persons by '
      'a recorder of servants', (tester) async {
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
    Future<bool> canBeOpenedToPersons() async {
      final audience = find.byKey(EditMeetingFieldsKeys.audience);
      await tester.ensureVisible(audience);
      await tester.tap(audience);
      await tester.pumpAndSettle();
      final canBe = tester
          .widgetList<DropdownMenuItem<MeetingAudience>>(
            find.byType(DropdownMenuItem<MeetingAudience>),
          )
          .firstWhere(
            (option) => option.value == MeetingAudience.personsAndServants,
          )
          .enabled;
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      return canBe;
    }

    expect(await canBeOpenedToPersons(), isTrue);
    final isEnabled = find.byKey(AutoAttendanceFieldsKeys.isEnabled);
    await harness.scrollTo(tester, isEnabled);
    await tester.tap(isEnabled);
    await tester.pumpAndSettle();

    expect(await canBeOpenedToPersons(), isFalse);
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
      AdvancedWeekdayFieldKeys.chipFor(DateTime.friday),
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
