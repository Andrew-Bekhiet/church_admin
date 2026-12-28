import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../utils.dart';
import '../support/attendance_export_fixture.dart';

void main() {
  group('AttendanceExportCubit', () {
    final fourthYear = AttendanceExportFixture.fourthYear;
    final fifthYear = AttendanceExportFixture.fifthYear;
    const downloadUrl = 'https://example.com/attendance.xlsx';
    const meeting = Meeting(
      id: 'meeting',
      name: 'اجتماع',
      audience: MeetingAudience.personsAndServants,
      isArchived: false,
    );
    final october = AttendanceExportFixture.daysOfOctober(1, 31);
    final options = AttendanceExportOptions(
      period: october,
      audience: MeetingAudience.personsAndServants,
    );
    final heldDays = {2, 9, 16}.map(AttendanceExportFixture.october).toSet();
    final savedFile = DataExportFile(
      path: '/exports/attendance.xlsx',
      lastModified: DateTime(2026, 10, 31),
    );
    final churchWideExporter = AttendanceExportFixture.userWith(
      permissions: {UserPermission.exportAllAttendance},
    );
    late AttendanceExportFixture fixture;
    late FakeLoggingService logging;

    setUpAll(() {
      registerFallbackValue(options.createRequestFor(meeting));
    });

    setUp(() {
      fixture = AttendanceExportFixture(user: churchWideExporter);
      logging = FakeLoggingService();
      initGlobalProviderContainer([
        loggingServiceProvider.overrideWithValue(logging),
      ]);
    });

    tearDown(defaultTearDown);

    AttendanceExportCubit createCubit({Meeting meeting = meeting}) =>
        fixture.createCubit(meeting: meeting, options: options);

    AttendanceExportForecast forecastIn(AttendanceExportCubit cubit) =>
        (cubit.state as AttendanceExportChoosing).forecast;

    void stubExport(Future<String> Function() answer) => when(
      () => fixture.functionsService.exportAttendance(any()),
    ).thenAnswer((_) => answer());

    void stubSavingFile() =>
        when(
          () => fixture.exportOperationsStorage.saveFile(
            downloadUrl: downloadUrl,
            deletionsCountBeforeRequest: any(
              named: 'deletionsCountBeforeRequest',
            ),
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((invocation) async {
          final onProgress =
              invocation.namedArguments[#onProgress] as void Function(double);
          onProgress(0.5);

          return savedFile;
        });

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      "drops the study year and gender chosen before a group's servants, whom "
      'they do not narrow',
      setUp: () {
        fixture.heldDays = heldDays;
        stubExport(() async => downloadUrl);
        stubSavingFile();
      },
      build: () => createCubit(
        meeting: meeting.copyWith(groupId: 'group'),
      ),
      act: (cubit) async {
        await pumpEventQueue();
        cubit
          ..toggleStudyYear(fourthYear)
          ..changeGender(Gender.male)
          ..changeAudience(MeetingAudience.onlyServants);
        await cubit.startExport();
      },
      verify: (cubit) => expect(
        cubit.state,
        AttendanceExportCompleted(
          options: options.copyWith(audience: MeetingAudience.onlyServants),
          file: savedFile,
        ),
      ),
    );

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'exports with the chosen options and ends with the saved file',
      setUp: () {
        fixture.heldDays = heldDays;
        stubExport(() async => downloadUrl);
        stubSavingFile();
      },
      build: createCubit,
      act: (cubit) async {
        await pumpEventQueue();
        cubit.changeAudience(MeetingAudience.onlyServants);
        await cubit.startExport();
      },
      skip: 2,
      expect: () {
        final chosen = options.copyWith(
          audience: MeetingAudience.onlyServants,
        );

        return [
          AttendanceExportInProgress(options: chosen),
          AttendanceExportInProgress(options: chosen, downloadProgress: 0.5),
          AttendanceExportCompleted(options: chosen, file: savedFile),
        ];
      },
      verify: (_) => verify(
        () => fixture.functionsService.exportAttendance(
          AttendanceExportRequest(
            meetingId: meeting.id,
            audience: 'onlyServants',
            firstDay: AttendanceExportFixture.october(1),
            lastDay: AttendanceExportFixture.october(31),
            studyYears: const {},
            isMale: null,
          ),
        ),
      ),
    );

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'a second tap does not start a second export',
      setUp: () {
        fixture.heldDays = heldDays;
        stubExport(() => Completer<String>().future);
      },
      build: createCubit,
      act: (cubit) async {
        await pumpEventQueue();
        unawaited(cubit.startExport());
        unawaited(cubit.startExport());
      },
      verify: (_) => verify(
        () => fixture.functionsService.exportAttendance(any()),
      ).called(1),
    );

    const forecastByServerReason = {
      'no-attendance-days': AttendanceExportWithoutDays(),
      'no-matching-people': AttendanceExportWithoutPeople(isFiltered: false),
    };
    for (final MapEntry(key: reason, value: forecast)
        in forecastByServerReason.entries) {
      blocTest<AttendanceExportCubit, AttendanceExportState>(
        'returns to the options when the server answers $reason',
        setUp: () {
          fixture.heldDays = heldDays;
          stubExport(
            () async => throw FirebaseFunctionsException(
              code: 'failed-precondition',
              message: '',
              details: {'reason': reason},
            ),
          );
        },
        build: createCubit,
        act: (cubit) async {
          await pumpEventQueue();
          await cubit.startExport();
        },
        verify: (cubit) {
          expect(forecastIn(cubit), forecast);
          expect(
            fixture.analytics.trackedEventsOf<AttendanceExportBlock>(),
            isEmpty,
          );
        },
      );
    }

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'goes back from a failure to the same options, where a chosen year can '
      'be removed',
      setUp: () {
        fixture.heldDays = heldDays;
        stubExport(
          () async => throw FirebaseFunctionsException(
            code: 'permission-denied',
            message: '',
          ),
        );
      },
      build: createCubit,
      act: (cubit) async {
        await pumpEventQueue();
        cubit
          ..toggleStudyYear(fourthYear)
          ..toggleStudyYear(fifthYear);
        await pumpEventQueue();
        await cubit.startExport();
        cubit
          ..editOptions()
          ..toggleStudyYear(fourthYear);
      },
      verify: (cubit) => expect(
        cubit.state,
        isA<AttendanceExportChoosing>().having(
          (state) => state.options.studyYears,
          'studyYears',
          {fifthYear.order},
        ),
      ),
    );

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'keeps the options after a failure so the export can be retried',
      setUp: () {
        fixture.heldDays = heldDays;
        stubSavingFile();
        var attempts = 0;
        stubExport(
          () async => attempts++ == 0
              ? throw FirebaseFunctionsException(
                  code: 'permission-denied',
                  message: '',
                )
              : downloadUrl,
        );
      },
      build: createCubit,
      act: (cubit) async {
        await pumpEventQueue();
        await cubit.startExport();
        await cubit.startExport();
      },
      skip: 2,
      expect: () => [
        AttendanceExportFailed(
          options: options,
          failure: AttendanceExportFailure.permissionDenied,
        ),
        AttendanceExportInProgress(options: options),
        AttendanceExportInProgress(options: options, downloadProgress: 0.5),
        AttendanceExportCompleted(options: options, file: savedFile),
      ],
    );

    final serverErrors = <(String, bool, AttendanceExportFailure, bool)>[
      ('unknown', false, AttendanceExportFailure.offline, false),
      ('unavailable', true, AttendanceExportFailure.unknown, true),
      ('deadline-exceeded', true, AttendanceExportFailure.timedOut, true),
      (
        'permission-denied',
        true,
        AttendanceExportFailure.permissionDenied,
        false,
      ),
    ];
    for (final (code, isConnected, failure, isReported) in serverErrors) {
      blocTest<AttendanceExportCubit, AttendanceExportState>(
        'a $code error ${isConnected ? 'with' : 'without'} internet is '
        '${failure.name} and is ${isReported ? '' : 'not '}reported',
        setUp: () {
          fixture
            ..heldDays = heldDays
            ..isConnected = isConnected;
          stubExport(
            () async =>
                throw FirebaseFunctionsException(code: code, message: ''),
          );
        },
        build: createCubit,
        act: (cubit) async {
          await pumpEventQueue();
          await cubit.startExport();
        },
        verify: (cubit) {
          expect(
            cubit.state,
            AttendanceExportFailed(options: options, failure: failure),
          );
          expect(
            fixture.analytics
                .trackedEventsOf<AttendanceExportFinish>()
                .single
                .failure,
            failure,
          );
          expect(logging.reportedExceptions, hasLength(isReported ? 1 : 0));
        },
      );
    }

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'tracks the start and the finish of an export that succeeds',
      setUp: () {
        fixture.heldDays = heldDays;
        stubExport(() async => downloadUrl);
        stubSavingFile();
      },
      build: createCubit,
      act: (cubit) async {
        await pumpEventQueue();
        await cubit.startExport();
      },
      verify: (_) {
        expect(
          fixture.analytics.trackedEventsOf<AttendanceExportStart>().single,
          isA<AttendanceExportStart>()
              .having((event) => event.meeting, 'meeting', meeting)
              .having((event) => event.options, 'options', options),
        );
        expect(
          fixture.analytics
              .trackedEventsOf<AttendanceExportFinish>()
              .single
              .failure,
          isNull,
        );
      },
    );

    late Completer<String> urlAfterSignOut;
    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'an export that finishes after its user signed out is not saved on the '
      'phone',
      setUp: () {
        urlAfterSignOut = Completer();
        fixture.heldDays = heldDays;
        stubExport(() => urlAfterSignOut.future);
        stubSavingFile();
      },
      build: createCubit,
      act: (cubit) async {
        await pumpEventQueue();
        final export = cubit.startExport();
        fixture.currentUser = null;
        urlAfterSignOut.complete(downloadUrl);
        await export;
      },
      verify: (_) => verifyNever(
        () => fixture.exportOperationsStorage.saveFile(
          downloadUrl: any(named: 'downloadUrl'),
          deletionsCountBeforeRequest: any(
            named: 'deletionsCountBeforeRequest',
          ),
          onProgress: any(named: 'onProgress'),
        ),
      ),
    );

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'a file is saved only while no saved files were deleted since the export '
      'started',
      setUp: () {
        fixture.heldDays = heldDays;
        stubExport(() async {
          fixture.savedFilesDeletionsCount = 1;

          return downloadUrl;
        });
        stubSavingFile();
      },
      build: createCubit,
      act: (cubit) async {
        await pumpEventQueue();
        await cubit.startExport();
      },
      verify: (_) => verify(
        () => fixture.exportOperationsStorage.saveFile(
          downloadUrl: downloadUrl,
          deletionsCountBeforeRequest: 0,
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1),
    );

    late Completer<String> url;
    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'the options cannot change while an export runs',
      setUp: () {
        url = Completer();
        fixture.heldDays = heldDays;
        stubExport(() => url.future);
        stubSavingFile();
      },
      build: createCubit,
      act: (cubit) async {
        await pumpEventQueue();
        final export = cubit.startExport();
        cubit
          ..changeAudience(MeetingAudience.onlyServants)
          ..changePeriod(AttendanceExportFixture.daysOfOctober(1, 2))
          ..editOptions();
        url.complete(downloadUrl);
        await export;
        cubit.editOptions();
      },
      skip: 1,
      expect: () => [
        AttendanceExportInProgress(options: options),
        AttendanceExportInProgress(options: options, downloadProgress: 0.5),
        AttendanceExportCompleted(options: options, file: savedFile),
        isA<AttendanceExportChoosing>().having(
          (state) => state.options,
          'options',
          options,
        ),
      ],
    );

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'leaving the screen during an export does not break it',
      setUp: () {
        url = Completer();
        fixture.heldDays = heldDays;
        stubExport(() => url.future);
        stubSavingFile();
      },
      build: createCubit,
      act: (cubit) async {
        await pumpEventQueue();
        final export = cubit.startExport();
        await cubit.close();
        url.complete(downloadUrl);
        await export;
      },
      errors: () => isEmpty,
    );
  });
}
