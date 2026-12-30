import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/body/record_attendance_loaded_view.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_presence_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_view_only_chip.dart';
import 'package:church_admin/src/features/fingerprint_attendance/presentation/widgets/fingerprint_last_sync_indicator.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/record_attendance_screen_harness.dart';

void main() {
  const meeting = Meeting(
    id: 'meeting-1',
    name: 'اجتماع ثانوي',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
  );
  const fingerprintMeeting = Meeting(
    id: 'friday-meeting',
    name: 'اجتماع الجمعة',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
    autoAttendanceWeekday: DateTime.friday,
    autoAttendanceStartTime: TimeOfDay(hour: 9, minute: 0),
    autoAttendanceEndTime: TimeOfDay(hour: 11, minute: 0),
  );
  final mina = Person(id: 'mina', name: 'مينا');

  late RecordAttendanceScreenHarness harness;

  setUpAll(RecordAttendanceScreenHarness.prepareSuite);

  setUp(() => harness = RecordAttendanceScreenHarness());

  Finder editingConfirmation() =>
      find.byKey(RecordAttendanceLoadedViewKeys.oldDayEditingConfirmation);

  RecordAttendanceScreenHarness.testScreen(
    'today offers no switch for editing an old day',
    (
      tester,
    ) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);

      await harness.openMenu(tester);

      expect(RecordAttendanceScreenHarness.oldDayEditing, findsNothing);
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'the view-only chip replaces the fingerprint sync time on an old day',
    (tester) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, fingerprintMeeting);

      await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);

      expect(RecordAttendanceScreenHarness.viewOnlyChip, findsOneWidget);
      expect(find.byKey(FingerprintLastSyncIndicatorKeys.self), findsNothing);
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'the fingerprint sync time returns while editing an old day',
    (tester) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, fingerprintMeeting);
      await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);

      await harness.toggleOldDayEditingFromMenu(tester);

      expect(RecordAttendanceScreenHarness.viewOnlyChip, findsNothing);
      expect(
        find.byKey(FingerprintLastSyncIndicatorKeys.self),
        findsOneWidget,
      );
    },
  );

  RecordAttendanceScreenHarness.testScreen('switching editing on confirms it', (
    tester,
  ) async {
    harness.install(
      permissions: RecordAttendanceScreenHarness.recorderPermissions,
      roster: [mina],
    );
    await harness.open(tester, meeting);
    await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);

    await harness.toggleOldDayEditingFromMenu(tester);

    expect(editingConfirmation(), findsOneWidget);
  });

  RecordAttendanceScreenHarness.testScreen(
    'switching editing on after losing the right confirms nothing',
    (tester) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);
      await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);
      await harness.openMenu(tester);

      await harness.changePermissions(
        tester,
        RecordAttendanceScreenHarness.viewerPermissions,
      );
      await tester.tap(RecordAttendanceScreenHarness.oldDayEditing);
      await tester.pumpAndSettle();

      expect(editingConfirmation(), findsNothing);
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'ending the editing confirms nothing',
    (tester) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);
      await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);
      await harness.toggleOldDayEditingFromMenu(tester);
      ScaffoldMessenger.of(
        tester.element(RecordAttendanceScreenHarness.cardOf(mina)),
      ).clearSnackBars();
      await tester.pumpAndSettle();

      await harness.toggleOldDayEditingFromMenu(tester);

      expect(editingConfirmation(), findsNothing);
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'the editing confirmation shows at once in place of an earlier undo',
    (tester) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);
      await tester.tap(RecordAttendanceScreenHarness.cardOf(mina));
      await tester.pumpAndSettle();
      await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);

      await harness.toggleOldDayEditingFromMenu(tester);

      expect(editingConfirmation(), findsOneWidget);
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'tapping a person today marks them present',
    (tester) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);

      await tester.tap(RecordAttendanceScreenHarness.cardOf(mina));
      await tester.pumpAndSettle();

      harness.verifyMarkedPresent(
        mina,
        on: RecordAttendanceScreenHarness.today,
      );
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'a long press on a person today opens their data',
    (tester) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);

      await tester.longPress(RecordAttendanceScreenHarness.cardOf(mina));
      await tester.pumpAndSettle();

      expect(
        harness.router.stack.last,
        ViewPersonRoute(id: mina.id, person: mina),
      );
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'a long press on the time a person attended changes it',
    (tester) async {
      final attendance = AttendanceRecord(
        id: 'attendance-mina',
        meetingId: meeting.id,
        personId: mina.id,
        datetime: DateTime(2026, 12, 26, 9, 30),
        asServant: false,
      );
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
        attendance: [attendance],
      );
      when(
        () => harness.meetings.updateAttendanceTime(
          attendanceRecordId: any(named: 'attendanceRecordId'),
          datetime: any(named: 'datetime'),
        ),
      ).thenAnswer((_) async => attendance);
      await harness.open(tester, meeting);

      await tester.longPress(find.byType(AttendancePresenceToggle));
      await tester.pumpAndSettle();
      Navigator.pop(
        tester.element(find.byType(TimePickerDialog)),
        const TimeOfDay(hour: 8, minute: 15),
      );
      await tester.pumpAndSettle();

      verify(
        () => harness.meetings.updateAttendanceTime(
          attendanceRecordId: attendance.id,
          datetime: DateTime(2026, 12, 26, 8, 15),
        ),
      );
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'tapping a person on an old day opens their data',
    (
      tester,
    ) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);
      await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);

      await tester.tap(RecordAttendanceScreenHarness.cardOf(mina));
      await tester.pumpAndSettle();

      expect(
        harness.router.stack.last,
        ViewPersonRoute(id: mina.id, person: mina),
      );
      harness.verifyNobodyMarkedPresent();
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'communion on an old day is only shown',
    (tester) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);
      await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);

      await tester.tap(
        RecordAttendanceScreenHarness.communionOf(mina),
      );
      await tester.pumpAndSettle();

      harness.verifyNoCommunionRecorded();
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'the communion setting is disabled on an old day',
    (
      tester,
    ) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);
      await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);

      await harness.openMenu(tester);

      expect(
        tester.getSemantics(RecordAttendanceScreenHarness.communionSetting),
        isSemantics(hasEnabledState: true, isEnabled: false),
      );
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'switching editing on lets an old day be marked',
    (
      tester,
    ) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);
      await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);

      await harness.toggleOldDayEditingFromMenu(tester);
      await tester.tap(RecordAttendanceScreenHarness.cardOf(mina));
      await tester.pumpAndSettle();

      harness.verifyMarkedPresent(
        mina,
        on: RecordAttendanceScreenHarness.oldDay,
      );
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'ending the editing makes the old day view-only again',
    (
      tester,
    ) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);
      await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);

      await harness.toggleOldDayEditingFromMenu(tester);
      await harness.toggleOldDayEditingFromMenu(tester);
      await tester.tap(RecordAttendanceScreenHarness.cardOf(mina));
      await tester.pumpAndSettle();

      harness.verifyNobodyMarkedPresent();
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'the view-only chip points to the menu item that switches editing on',
    (tester) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);
      await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);

      final chip = tester.widget<AttendanceViewOnlyChip>(
        RecordAttendanceScreenHarness.viewOnlyChip,
      );
      expect(chip.icon, Symbols.visibility);
      expect(
        chip.explanation,
        contains('«تعديل حضور هذا اليوم»'),
      );
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'each row says who attended and when, and who took communion',
    (tester) async {
      final mark = Person(id: 'mark', name: 'مرقس');
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina, mark],
        attendance: [
          AttendanceRecord(
            id: 'attendance-mina',
            meetingId: meeting.id,
            personId: mina.id,
            datetime: DateTime(2026, 12, 5, 18, 5),
            asServant: false,
          ),
        ],
        communicants: [mark],
      );
      await harness.open(tester, meeting);
      await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);

      expect(
        tester.getSemantics(RecordAttendanceScreenHarness.cardOf(mina)),
        isSemantics(label: 'مينا\nلم يُسجَّل تناول\nحاضر، ٦:٠٥ م'),
      );
      expect(
        tester.getSemantics(RecordAttendanceScreenHarness.cardOf(mark)),
        isSemantics(label: 'مرقس\nتناول\nغائب'),
      );
    },
  );
}
