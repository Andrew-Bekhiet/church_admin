import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/data_export/application/export_operations_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../utils.dart';
import '../support/attendance_export_fixture.dart';

void main() {
  group('AttendanceExportCubit during an export', () {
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
          final deletionsCountBeforeRequest =
              invocation.namedArguments[#deletionsCountBeforeRequest];
          if (deletionsCountBeforeRequest != fixture.savedFilesDeletionsCount) {
            throw const SavedExportsDeletedException();
          }

          final onProgress =
              invocation.namedArguments[#onProgress] as void Function(double);
          onProgress(0.5);

          return savedFile;
        });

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
      verify: (cubit) =>
          expect(cubit.state, AttendanceExportInProgress(options: options)),
    );

    blocTest<AttendanceExportCubit, AttendanceExportState>(
      'an export fails when the saved files were deleted since it started',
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
      verify: (cubit) => expect(
        cubit.state,
        AttendanceExportFailed(
          options: options,
          failure: AttendanceExportFailure.unknown,
        ),
      ),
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
