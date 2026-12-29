import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:material_ui/material_ui.dart' show DateTimeRange;
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';

import '../../../utils.dart';
import '../support/record_attendance_fixture.dart';

void main() {
  group('RecordAttendanceCubit', () {
    late RecordAttendanceFixture f;

    setUpAll(() {
      registerFallbackValue(RecordAttendanceFixture.makeMeeting());
      registerFallbackValue(
        MeetingAnalysisSubject(RecordAttendanceFixture.makeMeeting()),
      );
      registerFallbackValue(
        DateTimeRange(start: DateTime(2026), end: DateTime(2026)),
      );
    });

    setUp(() {
      f = RecordAttendanceFixture();
      addTearDown(f.dispose);
    });
    tearDown(defaultTearDown);

    group('optimistic marks', () {
      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'mark: server confirm clears optimistic entry, real id shown',
        setUp: () {
          f
            ..rosterPersons = [RecordAttendanceFixture.rosterPerson('p1')]
            ..markAttendanceRecord = RecordAttendanceFixture.makeRecord(
              'p1',
              id: 'server-id',
            );
        },
        build: () => f.createCubit(),
        act: (cubit) async {
          final ready = await cubit.stream
              .whereType<RecordAttendanceLoaded>()
              .firstWhere((s) => s.rosterStatus == RosterStatus.ready);

          final confirmed = cubit.stream
              .whereType<RecordAttendanceLoaded>()
              .firstWhere(
                (s) =>
                    s.entries.first.attended &&
                    s.entries.first.attendance?.id == 'server-id',
              );

          await cubit.toggleAttendance(ready.entries.first);
          f.attendanceController.add([
            RecordAttendanceFixture.makeRecord('p1', id: 'server-id'),
          ]);

          await confirmed;
        },
        verify: (cubit) {
          final state = cubit.state as RecordAttendanceLoaded;
          expect(state.entries.first.attended, isTrue);
          expect(state.entries.first.attendance?.id, 'server-id');
        },
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'unmark: server empty-list confirm clears optimistic absence',
        setUp: () {
          f
            ..rosterPersons = [RecordAttendanceFixture.rosterPerson('p1')]
            ..attendanceRecords = [RecordAttendanceFixture.makeRecord('p1')]
            ..unmarkAttendanceRecord = RecordAttendanceFixture.makeRecord('p1');
        },
        build: () => f.createCubit(),
        act: (cubit) async {
          await cubit.stream.whereType<RecordAttendanceLoaded>().firstWhere(
            (s) => s.entries.firstOrNull?.attended ?? false,
          );

          final state = cubit.state as RecordAttendanceLoaded;

          final cleared = cubit.stream
              .whereType<RecordAttendanceLoaded>()
              .firstWhere((s) => !s.entries.first.attended);

          await cubit.toggleAttendance(state.entries.first);
          f.attendanceController.add([]);
          await cleared;
        },
        verify: (cubit) {
          expect(
            (cubit.state as RecordAttendanceLoaded).entries.first.attended,
            isFalse,
          );
        },
      );
    });

    group('changing the attendance time on the selected day', () {
      final recorded = RecordAttendanceFixture.makeRecord('p1');
      final now = recorded.datetime.add(const Duration(hours: 2));

      Future<void> changeTimeOnceAttended(
        RecordAttendanceCubit cubit,
        DateTime time,
      ) async {
        final ready = await cubit.stream
            .whereType<RecordAttendanceLoaded>()
            .firstWhere((s) => s.entries.firstOrNull?.attended ?? false);

        await withClock(
          Clock.fixed(now),
          () => cubit.updateEntryAttendanceTime(
            ready.entries.first,
            TimeOfDay.fromDateTime(time),
          ),
        );
      }

      DateTime? shownTime(RecordAttendanceCubit cubit) =>
          (cubit.state as RecordAttendanceLoaded)
              .entries
              .first
              .attendance
              ?.datetime;

      setUp(() {
        f
          ..rosterPersons = [RecordAttendanceFixture.rosterPerson('p1')]
          ..attendanceRecords = [recorded];
        when(
          () => f.dao.updateAttendanceTime(
            attendanceRecordId: any(named: 'attendanceRecordId'),
            datetime: any(named: 'datetime'),
          ),
        ).thenAnswer((_) async => recorded);
      });

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'a time later than now keeps the recorded time',
        build: () => f.createCubit(),
        act: (cubit) => changeTimeOnceAttended(
          cubit,
          now.add(const Duration(hours: 1)),
        ),
        verify: (cubit) => expect(shownTime(cubit), recorded.datetime),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'a time later than now tells the user it cannot be in the future',
        build: () => f.createCubit(),
        act: (cubit) => changeTimeOnceAttended(
          cubit,
          now.add(const Duration(hours: 1)),
        ),
        verify: (_) => expect(f.presenter.shownErrors, hasLength(1)),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'a time earlier than now becomes the attendance time',
        build: () => f.createCubit(),
        act: (cubit) => changeTimeOnceAttended(
          cubit,
          now.subtract(const Duration(hours: 1)),
        ),
        verify: (cubit) => expect(
          shownTime(cubit),
          now.subtract(const Duration(hours: 1)),
        ),
      );
    });
  });
}
