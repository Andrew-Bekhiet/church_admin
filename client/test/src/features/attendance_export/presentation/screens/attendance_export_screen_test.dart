import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_completed_view.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_failed_view.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_options_view.dart';
import 'package:church_admin/src/features/attendance_export/presentation/widgets/attendance_export_period_field.dart';
import 'package:church_admin/src/features/attendance_export/presentation/widgets/attendance_export_start_bar.dart';
import 'package:church_admin/src/features/data_export/presentation/widgets/export_in_progress_body.dart';
import 'package:clock/clock.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_file_platform_interface/open_file_platform_interface.dart';

import '../../../../material_ui_test_app.dart';
import '../../../../support/calendar_dialog_tester.dart';
import '../../../../utils.dart';
import '../../support/attendance_export_fixture.dart';

void main() {
  final fourthYear = AttendanceExportFixture.fourthYear;
  final fifthYear = AttendanceExportFixture.fifthYear;
  final october = AttendanceExportFixture.daysOfOctober(1, 31);
  final heldDay = AttendanceExportFixture.october(9);
  final today = AttendanceExportFixture.october(24);
  const downloadUrl = 'https://example.com/attendance.xlsx';
  final savedFile = DataExportFile(
    path: '/exports/attendance.xlsx',
    lastModified: DateTime(2026),
  );
  const meetingOfEveryone = Meeting(
    id: 'meeting',
    name: 'اجتماع',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
    service: AttendanceExportFixture.service,
    serviceId: 'service',
  );
  final allOfOctober = AttendanceExportOptions(
    period: october,
    audience: MeetingAudience.personsAndServants,
  );
  final startButton = find.byKey(AttendanceExportStartBarKeys.start);
  late AttendanceExportFixture fixture;
  late _RecordingFileOpener fileOpener;

  setUpAll(() async {
    await initializeDateFormatting('ar');
    registerFallbackValue(allOfOctober.createRequestFor(meetingOfEveryone));
  });

  setUp(() {
    fixture =
        AttendanceExportFixture(
            user: AttendanceExportFixture.userWith(
              permissions: {UserPermission.exportAllAttendance},
            ),
          )
          ..heldDays = {heldDay}
          ..roster = [
            AttendanceExportFixture.createPersonRosterEntry(
              'mina',
              studyYear: fourthYear,
            ),
            AttendanceExportFixture.createPersonRosterEntry(
              'marina',
              studyYear: fifthYear,
            ),
            AttendanceExportFixture.createServantRosterEntry('kyrillos'),
          ];
    initGlobalProviderContainer(fixture.overrides);
    when(
      () => fixture.exportOperationsStorage.saveFile(
        downloadUrl: downloadUrl,
        deletionsCountBeforeRequest: any(
          named: 'deletionsCountBeforeRequest',
        ),
        onProgress: any(named: 'onProgress'),
      ),
    ).thenAnswer((_) async => savedFile);
    fileOpener = _RecordingFileOpener();
    final originalFileOpener = OpenFilePlatform.platform;
    OpenFilePlatform.platform = fileOpener;
    addTearDown(() => OpenFilePlatform.platform = originalFileOpener);
  });

  tearDown(defaultTearDown);

  Future<void> openScreen(
    WidgetTester tester, {
    Meeting meeting = meetingOfEveryone,
    AttendanceExportOptions? options,
  }) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: AttendanceExportScreen(
          meeting: meeting,
          initialOptions: options ?? allOfOctober,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void stubExport(Future<String> Function() answer) => when(
    () => fixture.functionsService.exportAttendance(any()),
  ).thenAnswer((_) => answer());

  void stubFailedExport() => stubExport(
    () async =>
        throw FirebaseFunctionsException(code: 'unavailable', message: ''),
  );

  AttendanceExportRequest verifyAndCaptureExportRequest() =>
      verify(
            () => fixture.functionsService.exportAttendance(captureAny()),
          ).captured.single
          as AttendanceExportRequest;

  Future<void> tapKey(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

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

  bool canStart(WidgetTester tester) =>
      tester.widget<ButtonStyleButton>(startButton).enabled;

  void testWidgetsToday(String description, WidgetTesterCallback body) =>
      testWidgets(
        description,
        (tester) => withClock(Clock.fixed(today), () => body(tester)),
      );

  testWidgets('exports the people chosen with the chips', (tester) async {
    stubFailedExport();
    await openScreen(tester);

    await tapKey(
      tester,
      AttendanceExportOptionsViewKeys.audienceFor(MeetingAudience.onlyPersons),
    );
    await tapKey(
      tester,
      AttendanceExportOptionsViewKeys.studyYearFor(fifthYear),
    );
    await tapKey(
      tester,
      AttendanceExportOptionsViewKeys.genderFor(Gender.female),
    );
    await tapKey(
      tester,
      AttendanceExportOptionsViewKeys.genderFor(Gender.male),
    );
    await tester.tap(startButton);
    await tester.pumpAndSettle();

    expect(
      verifyAndCaptureExportRequest(),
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
        await openScreen(tester, meeting: meeting, options: options);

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
      await openScreen(
        tester,
        options: allOfOctober.copyWith(
          period: AttendanceExportFixture.daysOfOctober(10, 10),
        ),
      );
      expect(canStart(tester), isFalse);

      await tapKey(tester, AttendanceExportPeriodFieldKeys.dates);
      await tester.tap(find.byType(CalendarDayWithIndicatorWidget));
      await tester.pumpAndSettle();
      await tester.confirmCalendar();

      expect(canStart(tester), isTrue);
    },
  );

  testWidgetsToday('exports a preset period, which needs no dates', (
    tester,
  ) async {
    stubFailedExport();
    await openScreen(tester);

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
      verifyAndCaptureExportRequest(),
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
      stubFailedExport();
      await openScreen(tester);

      await choosePeriod(tester, october);
      await tester.chooseDays(days);
      await tester.confirmCalendar();
      await tester.tap(startButton);
      await tester.pumpAndSettle();

      expect(
        verifyAndCaptureExportRequest(),
        allOfOctober
            .copyWith(period: period)
            .createRequestFor(meetingOfEveryone),
      );
    });
  }

  testWidgets('shows the progress and then opens and shares the finished '
      'file', (
    tester,
  ) async {
    final url = Completer<String>();
    stubExport(() => url.future);
    await openScreen(tester);

    await tester.tap(startButton);
    await tester.pump();
    expect(find.byType(ExportInProgressBody), findsOneWidget);

    url.complete(downloadUrl);
    await tester.pumpAndSettle();
    await tapKey(tester, AttendanceExportCompletedViewKeys.open);
    expect(fileOpener.openedPaths, [savedFile.path]);
    expect(find.byType(SnackBar), findsNothing);
    expect(
      fixture.analytics.trackedEventsOf<AttendanceExportFileOpen>(),
      hasLength(1),
    );
    expect(
      fixture.analytics.trackedEventsOf<AttendanceExportFileOpenFail>(),
      isEmpty,
    );

    await tapKey(tester, AttendanceExportCompletedViewKeys.share);
    expect(fixture.shareService.sharedPaths, [savedFile.path]);

    await tapKey(tester, AttendanceExportCompletedViewKeys.exportAnother);
    expect(canStart(tester), isTrue);
  });

  final failedOpenings =
      <
        String,
        (Future<OpenResult> Function(), AttendanceExportFileOpenFailure)
      >{
        'no app opens it': (
          () async => OpenResult(type: ResultType.noAppToOpen),
          AttendanceExportFileOpenFailure.noApp,
        ),
        'the file is gone': (
          () async => OpenResult(type: ResultType.fileNotFound),
          AttendanceExportFileOpenFailure.other,
        ),
        'the phone refuses': (
          () async => throw PlatformException(code: 'error'),
          AttendanceExportFileOpenFailure.other,
        ),
      };
  for (final MapEntry(key: reason, value: (answer, failure))
      in failedOpenings.entries) {
    testWidgets('says and tracks that the file did not open when $reason', (
      tester,
    ) async {
      fileOpener.answer = answer;
      stubExport(() async => downloadUrl);
      await openScreen(tester);
      await tester.tap(startButton);
      await tester.pumpAndSettle();

      await tapKey(tester, AttendanceExportCompletedViewKeys.open);

      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        fixture.analytics
            .trackedEventsOf<AttendanceExportFileOpenFail>()
            .single
            .failure,
        failure,
      );
    });
  }

  group('a failed export', () {
    for (final (code, canRetry) in [
      ('unavailable', true),
      ('internal', true),
      ('deadline-exceeded', true),
      ('permission-denied', false),
    ]) {
      testWidgets(
        '($code) ${canRetry ? 'can' : 'cannot'} be retried, and its options '
        'can be edited',
        (tester) async {
          stubExport(
            () async =>
                throw FirebaseFunctionsException(code: code, message: ''),
          );
          await openScreen(tester);

          await tester.tap(startButton);
          await tester.pumpAndSettle();

          expect(
            tester.any(find.byKey(AttendanceExportFailedViewKeys.retry)),
            canRetry,
          );
          await tapKey(tester, AttendanceExportFailedViewKeys.editOptions);
          expect(canStart(tester), isTrue);
        },
      );
    }

    testWidgets('is retried with the same options', (tester) async {
      stubFailedExport();
      await openScreen(tester);
      await tester.tap(startButton);
      await tester.pumpAndSettle();
      expect(
        verifyAndCaptureExportRequest(),
        allOfOctober.createRequestFor(meetingOfEveryone),
      );

      stubExport(() async => downloadUrl);
      await tapKey(tester, AttendanceExportFailedViewKeys.retry);

      expect(
        verifyAndCaptureExportRequest(),
        allOfOctober.createRequestFor(meetingOfEveryone),
      );
      expect(
        find.byKey(AttendanceExportCompletedViewKeys.open),
        findsOneWidget,
      );
    });
  });

  testWidgets('fits a 360 dp screen with text at twice its size', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 780)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await openScreen(tester);

    expect(tester.takeException(), isNull);
    expect(startButton.hitTestable(), findsOneWidget);
  });
}

class _RecordingFileOpener extends OpenFilePlatform {
  final openedPaths = <String?>[];
  Future<OpenResult> Function() answer = () async => OpenResult();

  @override
  Future<OpenResult> open(
    String? filePath, {
    String? type,
    bool isIOSAppOpen = false,
    String linuxDesktopName = 'xdg',
    bool linuxUseGio = false,
    bool linuxByProcess = false,
  }) {
    openedPaths.add(filePath);

    return answer();
  }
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
