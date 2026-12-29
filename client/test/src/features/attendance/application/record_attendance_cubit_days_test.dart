import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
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

    group('selectDate', () {
      final pickedDay = DateTime(2026, 7, 3);
      late StreamController<List<AttendanceRecord>> pickedDayRecords;

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'picking another day keeps the roster ready and shows the attendance '
        'recorded on that day',
        setUp: () {
          f.rosterPersons = [RecordAttendanceFixture.rosterPerson('p1')];
          pickedDayRecords =
              StreamController<List<AttendanceRecord>>.broadcast();
          addTearDown(pickedDayRecords.close);
          when(
            () => f.dao.streamAttendanceHistory(
              meetingId: any(named: 'meetingId'),
              fromDate: pickedDay,
              toDate: DateTime(2026, 7, 4),
            ),
          ).thenAnswer((_) => pickedDayRecords.stream);
        },
        build: () => f.createCubit(),
        act: (cubit) async {
          await RecordAttendanceFixture.readyRoster(cubit);

          cubit.selectDate(pickedDay);
          pickedDayRecords.add([
            AttendanceRecord(
              id: 'att-picked-day',
              meetingId: RecordAttendanceFixture.meetingId,
              personId: 'p1',
              datetime: pickedDay.add(const Duration(hours: 10)),
              asServant: false,
            ),
          ]);
          await pumpEventQueue();
        },
        expect: () => everyElement(
          isA<RecordAttendanceLoaded>().having(
            (s) => s.rosterStatus,
            'rosterStatus',
            RosterStatus.ready,
          ),
        ),
        verify: (cubit) {
          final state = cubit.state as RecordAttendanceLoaded;
          expect(state.selectedDate, pickedDay);
          expect(state.entries.single.attended, isTrue);
        },
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'the 25-hour DST fall-back day streams attendance up to the next '
        'midnight',
        build: () => f.createCubit(),
        act: (cubit) async {
          await cubit.stream.whereType<RecordAttendanceLoaded>().firstWhere(
            (s) => s.rosterStatus == RosterStatus.ready,
          );
          cubit.selectDate(DateTime(2026, 10, 29));
        },
        verify: (_) {
          verify(
            () => f.dao.streamAttendanceHistory(
              meetingId: any(named: 'meetingId'),
              fromDate: DateTime(2026, 10, 29),
              toDate: DateTime(2026, 10, 30),
            ),
          );
        },
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'the 23-hour DST spring-forward day streams attendance only up to the '
        'next midnight',
        build: () => f.createCubit(),
        act: (cubit) async {
          await cubit.stream.whereType<RecordAttendanceLoaded>().firstWhere(
            (s) => s.rosterStatus == RosterStatus.ready,
          );
          cubit.selectDate(DateTime(2026, 4, 24));
        },
        verify: (_) {
          verify(
            () => f.dao.streamAttendanceHistory(
              meetingId: any(named: 'meetingId'),
              fromDate: DateTime(2026, 4, 24),
              toDate: DateTime(2026, 4, 25),
            ),
          );
        },
      );
    });

    group('recordedDays', () {
      final recordedDate = DateTime(2026, 6, 15);

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'recordedDays from dao are emitted in loaded state',
        setUp: () {
          f.recordedDays = {recordedDate};
        },
        build: () => f.createCubit(),
        verify: (cubit) {
          final state = cubit.state as RecordAttendanceLoaded;
          expect(state.recordedDays, contains(recordedDate));
        },
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'marking attendance adds selectedDate to recordedDays',
        setUp: () {
          f
            ..rosterPersons = [RecordAttendanceFixture.rosterPerson('p1')]
            ..markAttendanceRecord = RecordAttendanceFixture.makeRecord('p1');
        },
        build: () => f.createCubit(),
        act: (cubit) async {
          final ready = await cubit.stream
              .whereType<RecordAttendanceLoaded>()
              .firstWhere((s) => s.rosterStatus == RosterStatus.ready);

          await cubit.toggleAttendance(ready.entries.first);
        },
        verify: (cubit) {
          final state = cubit.state as RecordAttendanceLoaded;
          expect(state.recordedDays, contains(state.selectedDate));
        },
      );
    });
  });
}
