import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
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
  );
  final mina = Person(id: 'mina', name: 'مينا');
  final now = DateTime.utc(2026, 12, 26, 10);
  final oldDay = DateTime(2026, 12, 5);
  const viewerPermissions = {UserPermission.readAllData};
  const recorderPermissions = {
    UserPermission.readAllData,
    UserPermission.recordAllAttendance,
  };

  late RecordAttendanceScreenHarness harness;

  setUpAll(() async {
    await initializeDateFormatting('ar');
    registerFallbackValue(meeting);
    registerFallbackValue(mina);
    registerFallbackValue(const MeetingAnalysisSubject(meeting));
    registerFallbackValue(
      DateTimeRange(start: DateTime(2026), end: DateTime(2026)),
    );
    for (final MapEntry(key: family, value: asset) in const {
      AppTypography.cairo: 'assets/fonts/Cairo-VariableFont.ttf',
      AppTypography.elMessiri: 'assets/fonts/ElMessiri-VariableFont.ttf',
    }.entries) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });

  setUp(() => harness = RecordAttendanceScreenHarness());

  Finder cardOf(Person person) =>
      find.byKey(AttendancePersonCardKeys.entry(person.id, asServant: false));

  Finder communionToggleOf(Person person) => find.descendant(
    of: cardOf(person),
    matching: find.byType(AttendanceKodasToggle),
  );

  Finder communionSetting() =>
      find.byKey(AttendanceOverflowMenuKeys.communionSetting);

  Finder oldDayEditing() =>
      find.byKey(AttendanceOverflowMenuKeys.oldDayEditing);

  Finder viewOnlyChip() => find.byKey(AttendanceViewOnlyChipKeys.self);

  Finder editingConfirmation() =>
      find.byKey(AttendanceAppBarKeys.oldDayEditingConfirmation);

  String explanationOf(WidgetTester tester) => tester
      .widget<AttendanceViewOnlyChip>(find.byType(AttendanceViewOnlyChip))
      .explanation;

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byType(AttendanceOverflowMenu));
    await tester.pumpAndSettle();
  }

  Future<void> toggleOldDayEditingFromMenu(WidgetTester tester) async {
    await openMenu(tester);
    await tester.tap(oldDayEditing());
    await tester.pumpAndSettle();
  }

  void verifyMarkedPresent(Person person) => verify(
    () => harness.meetings.markAttendance(
      meetingId: meeting.id,
      personId: person.id,
      datetime: any(named: 'datetime'),
      asServant: false,
    ),
  );

  void verifyNobodyMarkedPresent() => verifyNever(
    () => harness.meetings.markAttendance(
      meetingId: any(named: 'meetingId'),
      personId: any(named: 'personId'),
      datetime: any(named: 'datetime'),
      asServant: any(named: 'asServant'),
    ),
  );

  void verifyCommunionRecorded(Person person) => verify(
    () => harness.history.recordKodas(
      personId: person.id,
      day: any(named: 'day'),
    ),
  );

  void verifyNoCommunionRecorded() => verifyNever(
    () => harness.history.recordKodas(
      personId: any(named: 'personId'),
      day: any(named: 'day'),
    ),
  );

  void testOnFixedNow(String description, WidgetTesterCallback body) =>
      testWidgets(
        description,
        (tester) => withClock(Clock.fixed(now), () => body(tester)),
      );

  group('without the recording right', () {
    testOnFixedNow("tapping a person opens that person's data", (tester) async {
      harness.install(permissions: viewerPermissions, roster: [mina]);
      await harness.open(tester, meeting);

      await tester.tap(cardOf(mina));
      await tester.pumpAndSettle();

      expect(
        harness.router.stack.last,
        ViewPersonRoute(id: mina.id, person: mina),
      );
      verifyNobodyMarkedPresent();
    });

    testOnFixedNow('tapping the view-only chip explains why', (tester) async {
      harness.install(permissions: viewerPermissions, roster: [mina]);
      await harness.open(tester, meeting);
      final explanation = find.text(explanationOf(tester));
      expect(explanation, findsNothing);

      await tester.tap(viewOnlyChip());
      await tester.pump(kThemeAnimationDuration);

      expect(explanation, findsOneWidget);
    });

    testOnFixedNow('a screen reader hears the same explanation', (
      tester,
    ) async {
      harness.install(permissions: viewerPermissions, roster: [mina]);
      await harness.open(tester, meeting);

      expect(
        tester.getSemantics(viewOnlyChip()),
        isSemantics(label: explanationOf(tester)),
      );
    });

    testOnFixedNow('an old day offers no editing', (tester) async {
      harness.install(permissions: viewerPermissions, roster: [mina]);
      await harness.open(tester, meeting);
      await harness.pickDay(tester, oldDay);

      await openMenu(tester);

      expect(oldDayEditing(), findsNothing);
    });

    testOnFixedNow('communion can still be recorded', (tester) async {
      harness.install(permissions: viewerPermissions, roster: [mina]);
      await harness.open(tester, meeting);

      await tester.tap(communionToggleOf(mina));
      await tester.pumpAndSettle();

      verifyCommunionRecorded(mina);
    });

    testOnFixedNow('the communion setting of the meeting is not offered', (
      tester,
    ) async {
      harness.install(permissions: viewerPermissions, roster: [mina]);
      await harness.open(tester, meeting);

      await openMenu(tester);

      expect(communionSetting(), findsNothing);
    });

    testOnFixedNow('a screen reader hears each person as one absent button', (
      tester,
    ) async {
      harness.install(permissions: viewerPermissions, roster: [mina]);
      await harness.open(tester, meeting);

      expect(
        tester.getSemantics(cardOf(mina)),
        isSemantics(
          label: '${mina.name}\nغائب',
          isButton: true,
          hasTapAction: true,
          onTapHint: 'فتح البيانات',
        ),
      );
    });
  });

  group('with the recording right', () {
    testOnFixedNow('today offers no switch for editing an old day', (
      tester,
    ) async {
      harness.install(permissions: recorderPermissions, roster: [mina]);
      await harness.open(tester, meeting);

      await openMenu(tester);

      expect(oldDayEditing(), findsNothing);
    });

    testOnFixedNow(
      'the view-only chip replaces the fingerprint sync time on an old day',
      (tester) async {
        harness.install(permissions: recorderPermissions, roster: [mina]);
        await harness.open(tester, fingerprintMeeting);

        await harness.pickDay(tester, oldDay);

        expect(viewOnlyChip(), findsOneWidget);
        expect(find.byKey(FingerprintLastSyncIndicatorKeys.self), findsNothing);
      },
    );

    testOnFixedNow(
      'the fingerprint sync time returns while editing an old day',
      (tester) async {
        harness.install(permissions: recorderPermissions, roster: [mina]);
        await harness.open(tester, fingerprintMeeting);
        await harness.pickDay(tester, oldDay);

        await toggleOldDayEditingFromMenu(tester);

        expect(viewOnlyChip(), findsNothing);
        expect(
          find.byKey(FingerprintLastSyncIndicatorKeys.self),
          findsOneWidget,
        );
      },
    );

    testOnFixedNow('switching editing on confirms it', (tester) async {
      harness.install(permissions: recorderPermissions, roster: [mina]);
      await harness.open(tester, meeting);
      await harness.pickDay(tester, oldDay);

      await toggleOldDayEditingFromMenu(tester);

      expect(editingConfirmation(), findsOneWidget);
    });

    testOnFixedNow('ending the editing confirms nothing', (tester) async {
      harness.install(permissions: recorderPermissions, roster: [mina]);
      await harness.open(tester, meeting);
      await harness.pickDay(tester, oldDay);
      await toggleOldDayEditingFromMenu(tester);
      ScaffoldMessenger.of(tester.element(cardOf(mina))).clearSnackBars();
      await tester.pumpAndSettle();

      await toggleOldDayEditingFromMenu(tester);

      expect(editingConfirmation(), findsNothing);
    });

    testOnFixedNow(
      'the editing confirmation waits behind the undo of an earlier mark',
      (tester) async {
        harness.install(permissions: recorderPermissions, roster: [mina]);
        await harness.open(tester, meeting);
        await tester.tap(cardOf(mina));
        await tester.pumpAndSettle();
        await harness.pickDay(tester, oldDay);

        await toggleOldDayEditingFromMenu(tester);

        expect(find.byType(SnackBarAction), findsOneWidget);
        expect(editingConfirmation(), findsNothing);
      },
    );

    testOnFixedNow('tapping a person today marks them present', (tester) async {
      harness.install(permissions: recorderPermissions, roster: [mina]);
      await harness.open(tester, meeting);

      await tester.tap(cardOf(mina));
      await tester.pumpAndSettle();

      verifyMarkedPresent(mina);
    });

    testOnFixedNow('tapping a person on an old day opens their data', (
      tester,
    ) async {
      harness.install(permissions: recorderPermissions, roster: [mina]);
      await harness.open(tester, meeting);
      await harness.pickDay(tester, oldDay);

      await tester.tap(cardOf(mina));
      await tester.pumpAndSettle();

      expect(
        harness.router.stack.last,
        ViewPersonRoute(id: mina.id, person: mina),
      );
      verifyNobodyMarkedPresent();
    });

    testOnFixedNow('communion on an old day is only shown', (tester) async {
      harness.install(permissions: recorderPermissions, roster: [mina]);
      await harness.open(tester, meeting);
      await harness.pickDay(tester, oldDay);

      await tester.tap(
        find.descendant(
          of: cardOf(mina),
          matching: find.byType(AttendanceReadOnlyCommunionMark),
        ),
      );
      await tester.pumpAndSettle();

      verifyNoCommunionRecorded();
    });

    testOnFixedNow('the communion setting is disabled on an old day', (
      tester,
    ) async {
      harness.install(permissions: recorderPermissions, roster: [mina]);
      await harness.open(tester, meeting);
      await harness.pickDay(tester, oldDay);

      await openMenu(tester);

      expect(
        tester.getSemantics(communionSetting()),
        isSemantics(hasEnabledState: true, isEnabled: false),
      );
    });

    testOnFixedNow('switching editing on lets an old day be marked', (
      tester,
    ) async {
      harness.install(permissions: recorderPermissions, roster: [mina]);
      await harness.open(tester, meeting);
      await harness.pickDay(tester, oldDay);

      await toggleOldDayEditingFromMenu(tester);
      await tester.tap(cardOf(mina));
      await tester.pumpAndSettle();

      verifyMarkedPresent(mina);
    });

    testOnFixedNow('ending the editing makes the old day view-only again', (
      tester,
    ) async {
      harness.install(permissions: recorderPermissions, roster: [mina]);
      await harness.open(tester, meeting);
      await harness.pickDay(tester, oldDay);

      await toggleOldDayEditingFromMenu(tester);
      await toggleOldDayEditingFromMenu(tester);
      await tester.tap(cardOf(mina));
      await tester.pumpAndSettle();

      verifyNobodyMarkedPresent();
    });
  });

  testOnFixedNow(
    'a tap beside the communion circle records communion, not attendance',
    (tester) async {
      harness.install(permissions: recorderPermissions, roster: [mina]);
      await harness.open(tester, meeting);

      await tester.tapAt(
        tester.getTopLeft(communionToggleOf(mina)) + const Offset(3, 3),
      );
      await tester.pumpAndSettle();

      verifyCommunionRecorded(mina);
      verifyNobodyMarkedPresent();
    },
  );

  testOnFixedNow('a screen reader can record communion', (tester) async {
    harness.install(permissions: viewerPermissions, roster: [mina]);
    await harness.open(tester, meeting);

    expect(
      tester.getSemantics(communionToggleOf(mina)),
      isSemantics(hasTapAction: true, isButton: true),
    );
  });

  testOnFixedNow(
    'on a 360 wide phone, a long absence and an old last attendance fit '
    'beside the communion mark',
    (tester) async {
      tester.view
        ..physicalSize = const Size(360, 780)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      harness.install(
        permissions: recorderPermissions,
        roster: [mina],
        analyses: [
          PersonMeetingAttendanceAnalysis(
            personId: mina.id,
            meeting: meeting,
            asServant: false,
            heldDays: [
              for (var week = 0; week < 12; week++)
                DateTime(2026, 9, 5 + 7 * week),
            ],
            attendedDays: {DateTime(2026, 9, 5)},
          ),
        ],
      );
      await harness.open(tester, meeting);

      expect(tester.takeException(), isNull);
    },
  );
}
