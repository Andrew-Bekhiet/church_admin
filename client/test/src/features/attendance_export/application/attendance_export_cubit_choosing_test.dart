import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/attendance_export/application/attendance_export_cubit.dart';
import 'package:church_admin/src/features/attendance_export/application/attendance_export_state.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_forecast.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_options.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_export/domain/models/data_export_file.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;
import 'package:mocktail/mocktail.dart';

import '../support/attendance_export_fixture.dart';

void main() {
  group('AttendanceExportCubit, while choosing,', () {
    final fourthYear = AttendanceExportFixture.fourthYear;
    final fifthYear = AttendanceExportFixture.fifthYear;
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

    setUp(() {
      fixture = AttendanceExportFixture(user: churchWideExporter);
    });

    AttendanceExportCubit createCubit({
      AttendanceExportOptions? initialOptions,
    }) => fixture.createCubit(
      meeting: meeting,
      options: initialOptions ?? options,
    );

    AttendanceExportForecast forecastIn(AttendanceExportCubit cubit) =>
        (cubit.state as AttendanceExportChoosing).forecast;

    void failToLoadRosterUntilRetried() {
      int attempts = 0;
      when(
        () => fixture.meetingsDao.getMeetingRoster(
          meetingId: any(named: 'meetingId'),
          groupByStudyYear: any(named: 'groupByStudyYear'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => attempts++ == 0 ? throw Exception('offline') : const [],
      );
    }

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'offers the held days and study years, and says what the file would hold',
      setUp: () => fixture
        ..heldDays = heldDays
        ..roster = [
          AttendanceExportFixture.createPersonRosterEntry(
            'mina',
            studyYear: fourthYear,
          ),
          AttendanceExportFixture.createServantRosterEntry('kyrillos'),
        ],
      build: createCubit,
      expect: () => [
        AttendanceExportChoosing(
          options: options,
          studyYears: [fourthYear],
          heldDays: heldDays,
          forecast: AttendanceExportCounted(
            heldDaysCount: heldDays.length,
            rosterPersonsCount: 1,
            rosterServantsCount: 1,
          ),
        ),
      ],
    );

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'counts everyone on a roster of more than a thousand',
      setUp: () => fixture
        ..heldDays = heldDays
        ..roster = [
          for (var i = 0; i < 1001; i++)
            AttendanceExportFixture.createPersonRosterEntry(
              'person $i',
              studyYear: fourthYear,
            ),
        ],
      build: createCubit,
      verify: (cubit) => expect(
        forecastIn(cubit),
        AttendanceExportCounted(
          heldDaysCount: heldDays.length,
          rosterPersonsCount: 1001,
          rosterServantsCount: 0,
        ),
      ),
    );

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'counts again when an option changes',
      setUp: () => fixture
        ..heldDays = heldDays
        ..roster = [
          AttendanceExportFixture.createPersonRosterEntry(
            'mina',
            studyYear: fourthYear,
          ),
          AttendanceExportFixture.createPersonRosterEntry(
            'fady',
            studyYear: fifthYear,
          ),
        ],
      build: createCubit,
      act: (cubit) async {
        await pumpEventQueue();
        cubit
          ..changeAudience(MeetingAudience.onlyPersons)
          ..toggleStudyYear(fourthYear);
      },
      verify: (cubit) => expect(
        forecastIn(cubit),
        AttendanceExportCounted(
          heldDaysCount: heldDays.length,
          rosterPersonsCount: 1,
        ),
      ),
    );

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'does not export a period longer than the server accepts',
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
      'tracks a period that cannot be exported once, until one that can is '
      'chosen',
      setUp: () => fixture
        ..heldDays = {AttendanceExportFixture.october(9)}
        ..roster = [AttendanceExportFixture.createPersonRosterEntry('mina')],
      build: createCubit,
      act: (cubit) async {
        await pumpEventQueue();
        cubit
          ..changePeriod(AttendanceExportFixture.daysOfOctober(1, 2))
          ..changePeriod(AttendanceExportFixture.daysOfOctober(3, 4))
          ..changePeriod(october)
          ..changePeriod(AttendanceExportFixture.daysOfOctober(5, 6));
      },
      verify: (_) => expect(
        fixture.analytics.trackedEventsOf<AttendanceExportBlock>().map(
          (event) => (event.forecast, event.options.period),
        ),
        [
          (
            const AttendanceExportWithoutDays(),
            AttendanceExportFixture.daysOfOctober(1, 2),
          ),
          (
            const AttendanceExportWithoutDays(),
            AttendanceExportFixture.daysOfOctober(5, 6),
          ),
        ],
      ),
    );

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'can export when counting failed, even after another choice',
      setUp: () {
        failToLoadRosterUntilRetried();
        when(
          () => fixture.functionsService.exportAttendance(
            options.copyWith(gender: Gender.male).createRequestFor(meeting),
          ),
        ).thenAnswer((_) async => 'https://example.com/attendance.xlsx');
        when(
          () => fixture.exportOperationsStorage.saveFile(
            downloadUrl: any(named: 'downloadUrl'),
            deletionsCountBeforeRequest: any(
              named: 'deletionsCountBeforeRequest',
            ),
            onProgress: any(named: 'onProgress'),
          ),
        ).thenAnswer((_) async => savedFile);
      },
      build: createCubit,
      act: (cubit) async {
        await pumpEventQueue();
        cubit.changeGender(Gender.male);
        await cubit.startExport();
      },
      verify: (cubit) => expect(
        cubit.state,
        AttendanceExportCompleted(
          options: options.copyWith(gender: Gender.male),
          file: savedFile,
        ),
      ),
    );

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'counts again after a failure when the period changes',
      setUp: () {
        fixture.heldDays = heldDays;
        failToLoadRosterUntilRetried();
      },
      build: createCubit,
      act: (cubit) async {
        await pumpEventQueue();
        cubit.changePeriod(AttendanceExportFixture.daysOfOctober(1, 9));
      },
      verify: (cubit) => expect(
        forecastIn(cubit),
        isA<AttendanceExportCounted>().having(
          (forecast) => forecast.heldDaysCount,
          'heldDaysCount',
          2,
        ),
      ),
    );
  });
}
