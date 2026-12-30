import 'dart:async';

import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_file_open_failure.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_completed_view.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_failed_view.dart';
import 'package:church_admin/src/features/attendance_export/presentation/screens/attendance_export_options_view.dart';
import 'package:church_admin/src/features/data_export/presentation/widgets/export_in_progress_body.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_file_platform_interface/open_file_platform_interface.dart';

import '../../../../utils.dart';
import '../../support/attendance_export_fixture.dart';
import '../../support/attendance_export_screen_harness.dart';

void main() {
  const meetingOfEveryone = AttendanceExportScreenHarness.meetingOfEveryone;
  final allOfOctober = AttendanceExportScreenHarness.allOfOctober;
  final startButton = AttendanceExportScreenHarness.startButton;
  final fifthYear = AttendanceExportFixture.fifthYear;
  const downloadUrl = AttendanceExportScreenHarness.downloadUrl;
  final savedFile = AttendanceExportScreenHarness.savedFile;
  late AttendanceExportScreenHarness harness;

  setUpAll(AttendanceExportScreenHarness.setUpAll);

  setUp(() => harness = AttendanceExportScreenHarness()..install());

  tearDown(defaultTearDown);

  testWidgets('shows the progress and then opens and shares the finished '
      'file', (
    tester,
  ) async {
    final url = Completer<String>();
    harness.stubExport(() => url.future);
    await harness.open(tester);

    await tester.tap(startButton);
    await tester.pump();
    expect(find.byType(ExportInProgressBody), findsOneWidget);

    url.complete(downloadUrl);
    await tester.pumpAndSettle();
    await harness.tapKey(tester, AttendanceExportCompletedViewKeys.open);
    expect(harness.fileOpener.openedPaths, [savedFile.path]);
    expect(find.byType(SnackBar), findsNothing);
    expect(
      harness.fixture.analytics.trackedEventsOf<AttendanceExportFileOpen>(),
      hasLength(1),
    );
    expect(
      harness.fixture.analytics.trackedEventsOf<AttendanceExportFileOpenFail>(),
      isEmpty,
    );

    await harness.tapKey(tester, AttendanceExportCompletedViewKeys.share);
    expect(harness.fixture.shareService.sharedPaths, [savedFile.path]);

    await harness.tapKey(
      tester,
      AttendanceExportCompletedViewKeys.exportAnother,
    );
    expect(harness.canStart(tester), isTrue);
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
      harness.fileOpener.answer = answer;
      harness.stubExport(() async => downloadUrl);
      await harness.open(tester);
      await tester.tap(startButton);
      await tester.pumpAndSettle();

      await harness.tapKey(tester, AttendanceExportCompletedViewKeys.open);

      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        harness.fixture.analytics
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
          harness.stubExport(
            () async =>
                throw FirebaseFunctionsException(code: code, message: ''),
          );
          await harness.open(tester);

          await tester.tap(startButton);
          await tester.pumpAndSettle();

          expect(
            tester.any(find.byKey(AttendanceExportFailedViewKeys.retry)),
            canRetry,
          );
          await harness.tapKey(
            tester,
            AttendanceExportFailedViewKeys.editOptions,
          );
          expect(harness.canStart(tester), isTrue);
        },
      );
    }

    testWidgets('is retried with the options that were chosen', (tester) async {
      harness.stubFailedExport();
      await harness.open(tester);
      await harness.tapKey(
        tester,
        AttendanceExportOptionsViewKeys.studyYearFor(fifthYear),
      );
      final chosenRequest = allOfOctober
          .copyWith(studyYears: {fifthYear.order})
          .createRequestFor(meetingOfEveryone);
      await tester.tap(startButton);
      await tester.pumpAndSettle();
      expect(harness.verifyAndCaptureExportRequest(), chosenRequest);

      harness.stubExport(() async => downloadUrl);
      await harness.tapKey(tester, AttendanceExportFailedViewKeys.retry);

      expect(harness.verifyAndCaptureExportRequest(), chosenRequest);
      expect(
        find.byKey(AttendanceExportCompletedViewKeys.open),
        findsOneWidget,
      );
    });
  });
}
