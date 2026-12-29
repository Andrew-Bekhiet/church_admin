import 'dart:async';

import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/attendance/application/attendance_presence_filter.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_group_header.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_summary_bar.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_view_only_chip.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';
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
  final mina = Person(id: 'mina', name: 'مينا');

  late RecordAttendanceScreenHarness harness;

  setUpAll(RecordAttendanceScreenHarness.prepareSuite);

  setUp(() => harness = RecordAttendanceScreenHarness());

  String explanationOf(WidgetTester tester) => tester
      .widget<AttendanceViewOnlyChip>(
        RecordAttendanceScreenHarness.viewOnlyChip,
      )
      .explanation;

  Iterable<String> shownTextsOf(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText))
      .map((richText) => richText.text.toPlainText());

  String? summaryOf(WidgetTester tester, AttendancePresenceFilter filter) =>
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(AttendanceSummaryBarKeys.segmentFor(filter)),
              matching: find.byType(Text),
            ),
          )
          .data;

  String? studyYearCountsOf(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(AttendanceGroupHeaderKeys.counts)).data;

  group('without the recording right', () {
    RecordAttendanceScreenHarness.testScreen(
      "tapping a person opens that person's data",
      (tester) async {
        harness.install(
          permissions: RecordAttendanceScreenHarness.viewerPermissions,
          roster: [mina],
        );
        await harness.open(tester, meeting);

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
      'tapping the view-only chip explains why',
      (tester) async {
        harness.install(
          permissions: RecordAttendanceScreenHarness.viewerPermissions,
          roster: [mina],
        );
        await harness.open(tester, meeting);
        final explanation = explanationOf(tester);
        expect(shownTextsOf(tester), isNot(contains(explanation)));

        await tester.tap(RecordAttendanceScreenHarness.viewOnlyChip);
        await tester.pump(kThemeAnimationDuration);

        expect(shownTextsOf(tester), contains(explanation));
      },
    );

    RecordAttendanceScreenHarness.testScreen(
      'a screen reader hears the same explanation',
      (
        tester,
      ) async {
        harness.install(
          permissions: RecordAttendanceScreenHarness.viewerPermissions,
          roster: [mina],
        );
        await harness.open(tester, meeting);

        expect(
          tester.getSemantics(RecordAttendanceScreenHarness.viewOnlyChip),
          isSemantics(label: explanationOf(tester)),
        );
      },
    );

    RecordAttendanceScreenHarness.testScreen('an old day offers no editing', (
      tester,
    ) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.viewerPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);
      await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);

      await harness.openMenu(tester);

      expect(RecordAttendanceScreenHarness.oldDayEditing, findsNothing);
    });

    RecordAttendanceScreenHarness.testScreen(
      'communion can still be recorded',
      (tester) async {
        harness.install(
          permissions: RecordAttendanceScreenHarness.viewerPermissions,
          roster: [mina],
        );
        await harness.open(tester, meeting);

        await tester.tap(RecordAttendanceScreenHarness.communionOf(mina));
        await tester.pumpAndSettle();

        harness.verifyCommunionRecorded(
          mina,
          on: RecordAttendanceScreenHarness.today,
        );
      },
    );

    RecordAttendanceScreenHarness.testScreen(
      'the communion setting of the meeting is not offered',
      (
        tester,
      ) async {
        harness.install(
          permissions: RecordAttendanceScreenHarness.viewerPermissions,
          roster: [mina],
        );
        await harness.open(tester, meeting);

        await harness.openMenu(tester);

        expect(RecordAttendanceScreenHarness.communionSetting, findsNothing);
      },
    );

    RecordAttendanceScreenHarness.testScreen(
      'a screen reader hears each person as one absent button',
      (
        tester,
      ) async {
        harness.install(
          permissions: RecordAttendanceScreenHarness.viewerPermissions,
          roster: [mina],
        );
        await harness.open(tester, meeting);

        expect(
          tester.getSemantics(RecordAttendanceScreenHarness.cardOf(mina)),
          isSemantics(
            label: '${mina.name}\nغائب',
            isButton: true,
            hasTapAction: true,
            onTapHint: 'فتح البيانات',
          ),
        );
      },
    );

    RecordAttendanceScreenHarness.testScreen(
      'nobody is called absent before the records of the day arrive',
      (tester) async {
        harness.install(
          permissions: RecordAttendanceScreenHarness.viewerPermissions,
          roster: [mina],
        );
        final dayRecords = StreamController<List<AttendanceRecord>>();
        addTearDown(dayRecords.close);
        when(
          () => harness.meetings.streamAttendanceHistory(
            meetingId: any(named: 'meetingId'),
            fromDate: any(named: 'fromDate'),
            toDate: any(named: 'toDate'),
          ),
        ).thenAnswer((_) => dayRecords.stream);
        await harness.open(tester, meeting);
        expect(
          tester.getSemantics(RecordAttendanceScreenHarness.cardOf(mina)),
          isSemantics(label: mina.name),
        );
        expect(summaryOf(tester, AttendancePresenceFilter.present), '– حاضر');
        expect(summaryOf(tester, AttendancePresenceFilter.absent), '– غائب');
        expect(studyYearCountsOf(tester), '– حاضر | – غائب | ١ الكل');

        dayRecords.add(const []);
        await tester.pumpAndSettle();

        expect(
          tester.getSemantics(RecordAttendanceScreenHarness.cardOf(mina)),
          isSemantics(label: '${mina.name}\nغائب'),
        );
        expect(summaryOf(tester, AttendancePresenceFilter.present), '٠ حاضر');
        expect(summaryOf(tester, AttendancePresenceFilter.absent), '١ غائب');
        expect(studyYearCountsOf(tester), '٠ حاضر | ١ غائب | ١ الكل');
      },
    );

    for (final filter in [
      AttendancePresenceFilter.present,
      AttendancePresenceFilter.absent,
    ]) {
      RecordAttendanceScreenHarness.testScreen(
        'the ${filter.name} filter waits for the records of the day',
        (tester) async {
          harness.install(
            permissions: RecordAttendanceScreenHarness.viewerPermissions,
            roster: [mina],
          );
          final dayRecords = StreamController<List<AttendanceRecord>>();
          addTearDown(dayRecords.close);
          when(
            () => harness.meetings.streamAttendanceHistory(
              meetingId: any(named: 'meetingId'),
              fromDate: any(named: 'fromDate'),
              toDate: any(named: 'toDate'),
            ),
          ).thenAnswer((_) => dayRecords.stream);
          await harness.open(tester, meeting);

          await tester.tap(
            find.byKey(AttendanceSummaryBarKeys.segmentFor(filter)),
          );
          await tester.pump();

          expect(find.byType(CircularProgressIndicator), findsOneWidget);
          expect(RecordAttendanceScreenHarness.cardOf(mina), findsNothing);

          dayRecords.add(const []);
          await tester.pumpAndSettle();

          expect(find.byType(CircularProgressIndicator), findsNothing);
          expect(
            RecordAttendanceScreenHarness.cardOf(mina),
            filter == AttendancePresenceFilter.absent
                ? findsOneWidget
                : findsNothing,
          );
        },
      );
    }

    RecordAttendanceScreenHarness.testScreen(
      'the view-only chip blames the missing right',
      (tester) async {
        harness.install(
          permissions: RecordAttendanceScreenHarness.viewerPermissions,
          roster: [mina],
        );
        await harness.open(tester, meeting);

        final chip = tester.widget<AttendanceViewOnlyChip>(
          RecordAttendanceScreenHarness.viewOnlyChip,
        );
        expect(chip.icon, Symbols.lock);
        expect(chip.explanation, 'للعرض فقط، ليست لديك صلاحية تسجيل الحضور');
      },
    );

    RecordAttendanceScreenHarness.testScreen(
      'communion of an old day can still be recorded and undone',
      (tester) async {
        harness.install(
          permissions: RecordAttendanceScreenHarness.viewerPermissions,
          roster: [mina],
        );
        await harness.open(tester, meeting);
        await harness.pickDay(tester, RecordAttendanceScreenHarness.oldDay);

        await tester.tap(RecordAttendanceScreenHarness.communionOf(mina));
        await tester.pumpAndSettle();
        harness.verifyCommunionRecorded(
          mina,
          on: RecordAttendanceScreenHarness.oldDay,
        );

        await tester.tap(find.byType(SnackBarAction));
        await tester.pumpAndSettle();
        harness.verifyRecordedCommunionTakenBack();
      },
    );
  });

  RecordAttendanceScreenHarness.testScreen(
    'a tap beside the communion circle records communion, not attendance',
    (tester) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);

      await tester.tapAt(
        tester.getTopLeft(
              RecordAttendanceScreenHarness.communionOf(mina),
            ) +
            const Offset(3, 3),
      );
      await tester.pumpAndSettle();

      harness
        ..verifyCommunionRecorded(mina, on: RecordAttendanceScreenHarness.today)
        ..verifyNobodyMarkedPresent();
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'a screen reader can record communion',
    (tester) async {
      harness.install(
        permissions: RecordAttendanceScreenHarness.viewerPermissions,
        roster: [mina],
      );
      await harness.open(tester, meeting);

      expect(
        tester.getSemantics(
          RecordAttendanceScreenHarness.communionOf(mina),
        ),
        isSemantics(hasTapAction: true, isButton: true),
      );
    },
  );

  RecordAttendanceScreenHarness.testScreen(
    'on a 360 wide phone, a long absence and an old last attendance fit '
    'beside the communion mark',
    (tester) async {
      tester.view
        ..physicalSize = const Size(360, 780)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      harness.install(
        permissions: RecordAttendanceScreenHarness.recorderPermissions,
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
