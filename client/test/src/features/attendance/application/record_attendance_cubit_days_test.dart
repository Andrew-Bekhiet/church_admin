import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:flutter_test/flutter_test.dart';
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

      void recordOnServer(List<AttendanceRecord> records) {
        f.rosterPersons = [
          for (final record in records)
            RecordAttendanceFixture.rosterPerson(record.personId),
        ];
        when(
          () => f.dao.streamAttendanceHistory(
            meetingId: any(named: 'meetingId'),
            fromDate: any(named: 'fromDate'),
            toDate: any(named: 'toDate'),
          ),
        ).thenAnswer((query) {
          final from = query.namedArguments[#fromDate] as DateTime;
          final to = query.namedArguments[#toDate] as DateTime;

          return Stream.value([
            for (final record in records)
              if (!record.datetime.isBefore(from) &&
                  record.datetime.isBefore(to))
                record,
          ]);
        });
      }

      AttendanceRecord recordOf(String personId, DateTime datetime) =>
          AttendanceRecord(
            id: 'att-$personId',
            meetingId: RecordAttendanceFixture.meetingId,
            personId: personId,
            datetime: datetime,
            asServant: false,
          );

      Future<void> openDay(RecordAttendanceCubit cubit, DateTime day) async {
        await cubit.stream.whereType<RecordAttendanceLoaded>().firstWhere(
          (s) => s.rosterStatus == RosterStatus.ready,
        );
        cubit.selectDate(day);
        await pumpEventQueue();
      }

      List<String> attendedIds(RecordAttendanceCubit cubit) => [
        for (final entry in (cubit.state as RecordAttendanceLoaded).entries)
          if (entry.attended) entry.person.id,
      ];

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'the 25-hour DST fall-back day shows attendance recorded just before '
        'the next midnight',
        setUp: () => recordOnServer([
          recordOf(
            'p1',
            DateTime(2026, 10, 30).subtract(const Duration(minutes: 30)),
          ),
        ]),
        build: () => f.createCubit(),
        act: (cubit) => openDay(cubit, DateTime(2026, 10, 29)),
        verify: (cubit) => expect(attendedIds(cubit), ['p1']),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'the 23-hour DST spring-forward day leaves out attendance recorded '
        'just after the next midnight',
        setUp: () => recordOnServer([
          recordOf('p1', DateTime(2026, 4, 24, 23, 30)),
          recordOf('p2', DateTime(2026, 4, 25, 0, 30)),
        ]),
        build: () => f.createCubit(),
        act: (cubit) => openDay(cubit, DateTime(2026, 4, 24)),
        verify: (cubit) => expect(attendedIds(cubit), ['p1']),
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
