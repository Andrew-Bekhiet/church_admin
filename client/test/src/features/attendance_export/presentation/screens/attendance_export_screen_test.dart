import 'package:church_admin/src/features/attendance/presentation/widgets/calendar_day_with_indicator_widget.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_options.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_options_view.dart';
import 'package:church_admin/src/features/attendance_export/presentation/widgets/attendance_export_period_field.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../support/calendar_dialog_tester.dart';
import '../../../../utils.dart';
import '../../support/attendance_export_fixture.dart';
import '../../support/attendance_export_screen_harness.dart';

void main() {
  const meetingOfEveryone = AttendanceExportScreenHarness.meetingOfEveryone;
  final allOfOctober = AttendanceExportScreenHarness.allOfOctober;
  final startButton = AttendanceExportScreenHarness.startButton;
  final heldDay = AttendanceExportScreenHarness.heldDay;
  final fourthYear = AttendanceExportFixture.fourthYear;
  final fifthYear = AttendanceExportFixture.fifthYear;
  final october = AttendanceExportFixture.daysOfOctober(1, 31);
  final today = AttendanceExportFixture.october(24);
  late AttendanceExportScreenHarness harness;

  setUpAll(AttendanceExportScreenHarness.setUpAll);

  setUp(() => harness = AttendanceExportScreenHarness()..install());

  tearDown(defaultTearDown);

  Future<void> choosePeriod(
    WidgetTester tester,
    DateTimeRangePreset preset,
  ) async {
    await tester.tap(find.byKey(AttendanceExportPeriodFieldKeys.preset));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(AttendanceExportPeriodFieldKeys.optionFor(preset)).last,
    );
    await tester.pumpAndSettle();
  }

  void testWidgetsToday(String description, WidgetTesterCallback body) =>
      testWidgets(
        description,
        (tester) => withClock(Clock.fixed(today), () => body(tester)),
      );

  testWidgets('exports the people chosen with the chips', (tester) async {
    harness.stubFailedExport();
    await harness.open(tester);

    await harness.tapKey(
      tester,
      AttendanceExportOptionsViewKeys.audienceFor(MeetingAudience.onlyPersons),
    );
    await harness.tapKey(
      tester,
      AttendanceExportOptionsViewKeys.studyYearFor(fifthYear),
    );
    await harness.tapKey(
      tester,
      AttendanceExportOptionsViewKeys.genderFor(Gender.female),
    );
    await harness.tapKey(
      tester,
      AttendanceExportOptionsViewKeys.genderFor(Gender.male),
    );
    await tester.tap(startButton);
    await tester.pumpAndSettle();

    expect(
      harness.verifyAndCaptureExportRequest(),
      AttendanceExportOptions(
        period: october,
        audience: MeetingAudience.onlyPersons,
        studyYears: {fifthYear.order},
        gender: Gender.male,
      ).createRequestFor(meetingOfEveryone),
    );
  });

  group('offers a choice only where the meeting has one', () {
    final cases = <String, (Meeting, AttendanceExportOptions, Set<_Choice>)>{
      'a whole service': (
        meetingOfEveryone,
        allOfOctober,
        {_Choice.audience, _Choice.studyYear, _Choice.gender},
      ),
      'the girls of one year': (
        Meeting(
          id: 'girls',
          name: 'اجتماع',
          audience: MeetingAudience.onlyPersons,
          isArchived: false,
          service: AttendanceExportFixture.service,
          serviceId: 'service',
          serviceStudyYear: 4,
          studyYear: fourthYear,
          serviceGender: Gender.female,
        ),
        AttendanceExportOptions(
          period: october,
          audience: MeetingAudience.onlyPersons,
        ),
        {},
      ),
      'the servants of a group': (
        const Meeting(
          id: 'group-meeting',
          name: 'اجتماع',
          audience: MeetingAudience.personsAndServants,
          isArchived: false,
          group: Group(id: 'group', name: 'مجموعة'),
          groupId: 'group',
        ),
        AttendanceExportOptions(
          period: october,
          audience: MeetingAudience.onlyServants,
        ),
        {_Choice.audience},
      ),
    };

    for (final MapEntry(key: people, value: (meeting, options, offered))
        in cases.entries) {
      testWidgets('for $people', (tester) async {
        await harness.open(tester, meeting: meeting, options: options);

        expect(
          _Choice.values.where((choice) => tester.any(find.byKey(choice.key))),
          unorderedEquals(offered),
        );
      });
    }
  });

  testWidgetsToday(
    'cannot start for a day without a meeting until another day is '
    'chosen',
    (tester) async {
      await harness.open(
        tester,
        options: allOfOctober.copyWith(
          period: AttendanceExportFixture.daysOfOctober(10, 10),
        ),
      );
      expect(harness.canStart(tester), isFalse);

      await harness.tapKey(tester, AttendanceExportPeriodFieldKeys.dates);
      await tester.tap(find.byType(CalendarDayWithIndicatorWidget));
      await tester.pumpAndSettle();
      await tester.confirmCalendar();

      expect(harness.canStart(tester), isTrue);
    },
  );

  testWidgetsToday('exports a preset period, which needs no dates', (
    tester,
  ) async {
    harness.stubFailedExport();
    await harness.open(tester);

    final pastYear = PastYearDateTimeRangePreset();
    expect(pastYear.range.end, today);
    await choosePeriod(tester, pastYear);

    final dates = tester.widget<ListTile>(
      find.byKey(AttendanceExportPeriodFieldKeys.dates),
    );
    expect(dates.onTap, isNull);
    await tester.tap(startButton);
    await tester.pumpAndSettle();
    expect(
      harness.verifyAndCaptureExportRequest(),
      allOfOctober
          .copyWith(period: pastYear)
          .createRequestFor(meetingOfEveryone),
    );
  });

  final periodsByDays = <String, (List<int>, DateTimeRangePreset)>{
    'the days between two chosen': (
      [9, 20],
      AttendanceExportFixture.daysOfOctober(9, 20),
    ),
    'one chosen day': ([9], SingleDayDateTimeRangePreset(day: heldDay)),
  };
  for (final MapEntry(key: name, value: (days, period))
      in periodsByDays.entries) {
    testWidgetsToday('exports $name in the custom period', (tester) async {
      harness.stubFailedExport();
      await harness.open(tester);

      await choosePeriod(tester, october);
      await tester.chooseDays(days);
      await tester.confirmCalendar();
      await tester.tap(startButton);
      await tester.pumpAndSettle();

      expect(
        harness.verifyAndCaptureExportRequest(),
        allOfOctober
            .copyWith(period: period)
            .createRequestFor(meetingOfEveryone),
      );
    });
  }

  testWidgets('fits a 360 dp screen with text at twice its size', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 780)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await harness.open(tester);

    expect(tester.takeException(), isNull);
    expect(startButton.hitTestable(), findsOneWidget);
  });
}

enum _Choice {
  audience,
  studyYear,
  gender;

  Key get key => switch (this) {
    audience => AttendanceExportOptionsViewKeys.audienceFor(
      MeetingAudience.onlyPersons,
    ),
    studyYear => AttendanceExportOptionsViewKeys.allStudyYears,
    gender => AttendanceExportOptionsViewKeys.genderFor(Gender.any),
  };
}
