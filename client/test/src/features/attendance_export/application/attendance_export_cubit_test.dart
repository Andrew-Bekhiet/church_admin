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

    setUpAll(() {
      registerFallbackValue(meeting);
      registerFallbackValue(options);
    });

    setUp(() {
      fixture = AttendanceExportFixture(user: churchWideExporter);
      initGlobalProviderContainer([
        loggingServiceProvider.overrideWithValue(FakeLoggingService()),
      ]);
    });

    tearDown(defaultTearDown);

    AttendanceExportCubit createCubit({
      Meeting meeting = meeting,
      AttendanceExportOptions? initialOptions,
    }) => fixture.createCubit(
      meeting: meeting,
      options: initialOptions ?? options,
    );

    AttendanceExportForecast forecastIn(AttendanceExportCubit cubit) =>
        (cubit.state as AttendanceExportChoosing).forecast;

    void stubExport(Future<String> Function() answer) => when(
      () => fixture.functionsService.exportAttendance(
        meeting: any(named: 'meeting'),
        options: any(named: 'options'),
      ),
    ).thenAnswer((_) => answer());

    void stubSavingFile() =>
        when(
          () => fixture.exportOperationsStorage.saveFile(
            downloadUrl: downloadUrl,
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((invocation) async {
          final onProgress =
              invocation.namedArguments[#onProgress] as void Function(double);
          onProgress(0.5);

          return savedFile;
        });

    group('counts what the file would hold', () {
      blocTest<AttendanceExportCubit, AttendanceExportState>(
        'as the held days, the persons and the servants',
        setUp: () {
          fixture
            ..heldDays = heldDays
            ..roster = [
              AttendanceExportFixture.person('mina', studyYear: fifthYear),
              AttendanceExportFixture.person('mariam', studyYear: fourthYear),
              AttendanceExportFixture.servant('kyrillos'),
            ];
        },
        build: createCubit,
        expect: () => [
          AttendanceExportChoosing(
            options: options,
            studyYears: [fourthYear, fifthYear],
            heldDays: heldDays,
            forecast: AttendanceExportCounted(
              heldDaysCount: heldDays.length,
              personsCount: 2,
              servantsCount: 1,
            ),
          ),
        ],
      );

      blocTest<AttendanceExportCubit, AttendanceExportState>(
        'without the persons the servant may not export, nor their study year',
        setUp: () {
          fixture =
              AttendanceExportFixture(
                  user: AttendanceExportFixture.userWith(
                    adminOn: [
                      AdminOnData(
                        permissionId: 'p',
                        service: AttendanceExportFixture.service,
                        serviceStudyYearData: fourthYear,
                        serviceAllowExportAttendance: true,
                      ),
                    ],
                  ),
                )
                ..heldDays = {heldDays.first}
                ..roster = [
                  AttendanceExportFixture.person('mina', studyYear: fifthYear),
                  AttendanceExportFixture.person(
                    'mariam',
                    studyYear: fourthYear,
                  ),
                ];
        },
        build: () => createCubit(
          meeting: meeting.copyWith(
            serviceId: AttendanceExportFixture.service.id,
          ),
        ),
        verify: (cubit) => expect(
          cubit.state,
          AttendanceExportChoosing(
            options: options,
            studyYears: [fourthYear],
            heldDays: {heldDays.first},
            forecast: const AttendanceExportCounted(
              heldDaysCount: 1,
              personsCount: 1,
              servantsCount: 0,
            ),
          ),
        ),
      );

      blocTest<AttendanceExportCubit, AttendanceExportState>(
        'again when the study year or gender changes, leaving out the servants '
        'it cannot match',
        setUp: () {
          fixture
            ..heldDays = {heldDays.first}
            ..roster = [
              AttendanceExportFixture.person('mina', studyYear: fourthYear),
              AttendanceExportFixture.person(
                'mariam',
                studyYear: fourthYear,
                gender: Gender.female,
              ),
              AttendanceExportFixture.person('fady', studyYear: fifthYear),
              AttendanceExportFixture.servant('kyrillos'),
            ];
        },
        build: createCubit,
        act: (cubit) async {
          await pumpEventQueue();
          cubit
            ..toggleStudyYear(fourthYear)
            ..changeGender(Gender.female);
        },
        verify: (cubit) => expect(
          forecastIn(cubit),
          const AttendanceExportCounted(heldDaysCount: 1, personsCount: 1),
        ),
      );

      blocTest<AttendanceExportCubit, AttendanceExportState>(
        'as the days only when the meeting is archived and has no roster',
        setUp: () => fixture.heldDays = heldDays,
        build: () => createCubit(meeting: meeting.copyWith(isArchived: true)),
        verify: (cubit) => expect(
          forecastIn(cubit),
          AttendanceExportCounted(heldDaysCount: heldDays.length),
        ),
      );

      blocTest<AttendanceExportCubit, AttendanceExportState>(
        'again when the period changes, up to and including its last day',
        setUp: () => fixture.heldDays = heldDays,
        build: createCubit,
        act: (cubit) async {
          await pumpEventQueue();
          cubit.changePeriod(AttendanceExportFixture.daysOfOctober(3, 16));
        },
        verify: (cubit) => expect(
          forecastIn(cubit),
          const AttendanceExportCounted(
            heldDaysCount: 2,
            personsCount: 0,
            servantsCount: 0,
          ),
        ),
      );
    });

    group('can', () {
      final forecastByScenario =
          <String, (Set<DateTime>, MeetingAudience, bool)>{
            'not start for a period without a meeting day': (
              {DateTime(2026, 9, 25)},
              MeetingAudience.personsAndServants,
              false,
            ),
            'not start for persons when none match': (
              heldDays,
              MeetingAudience.onlyPersons,
              false,
            ),
            'start for servants it cannot count': (
              heldDays,
              MeetingAudience.personsAndServants,
              true,
            ),
          };

      for (final MapEntry(
            key: scenario,
            value: (heldDays, audience, canExport),
          )
          in forecastByScenario.entries) {
        blocTest<AttendanceExportCubit, AttendanceExportState>(
          scenario,
          setUp: () => fixture.heldDays = heldDays,
          build: () => createCubit(
            initialOptions: options.copyWith(
              audience: audience,
              gender: Gender.male,
            ),
          ),
          verify: (cubit) => expect(forecastIn(cubit).canExport, canExport),
        );
      }

      blocTest<AttendanceExportCubit, AttendanceExportState>(
        'not start for a period longer than the server accepts',
        build: () => createCubit(
          initialOptions: options.copyWith(
            period: CustomDateTimeRangePreset(
              range: DateTimeRange(
                start: DateTime(2025),
                end: DateTime(2026, 1, 2),
              ),
            ),
          ),
        ),
        act: (cubit) => cubit.startExport(),
        verify: (cubit) =>
            expect(forecastIn(cubit), const AttendanceExportPeriodTooLong()),
      );

      blocTest<AttendanceExportCubit, AttendanceExportState>(
        'start when counting failed, even after another choice',
        setUp: () => when(
          () => fixture.meetingsDao.getMeetingRoster(
            meetingId: any(named: 'meetingId'),
            groupByStudyYear: any(named: 'groupByStudyYear'),
          ),
        ).thenAnswer((_) async => throw Exception('offline')),
        build: createCubit,
        act: (cubit) async {
          await pumpEventQueue();
          cubit.changeGender(Gender.male);
        },
        verify: (cubit) =>
            expect(forecastIn(cubit), const AttendanceExportCountFailed()),
      );
    });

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
          meeting: meeting,
          options: options.copyWith(audience: MeetingAudience.onlyServants),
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
        () => fixture.functionsService.exportAttendance(
          meeting: any(named: 'meeting'),
          options: any(named: 'options'),
        ),
      ).called(1),
    );

    const forecastByServerReason = {
      'no-attendance-days': AttendanceExportWithoutDays(),
      'no-matching-people': AttendanceExportWithoutPeople(),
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
        verify: (cubit) => expect(forecastIn(cubit), forecast),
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
                  code: 'unavailable',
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
          failure: AttendanceExportFailure.offline,
        ),
        AttendanceExportInProgress(options: options),
        AttendanceExportInProgress(options: options, downloadProgress: 0.5),
        AttendanceExportCompleted(options: options, file: savedFile),
      ],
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
