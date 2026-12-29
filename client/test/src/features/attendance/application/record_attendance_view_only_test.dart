import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:mocktail/mocktail.dart';

import '../../../utils.dart';
import '../support/record_attendance_fixture.dart';

void main() {
  final today = RecordAttendanceFixture.today;
  final sevenDaysAgo = DateTime(2026, 6, 25);
  final eightDaysAgo = DateTime(2026, 6, 24);
  final nineDaysAgo = DateTime(2026, 6, 23);
  final recordsPersons =
      RecordAttendanceFixture.userWithPersonsOnlyRecordRights();
  final recordsNobody = RecordAttendanceFixture.userWithoutRecordRights();
  final recordsBoth = RecordAttendanceFixture.userWithBothRecordRights();
  final recordsServants = RecordAttendanceFixture.userWithPermissions({
    UserPermission.readAllData,
    UserPermission.recordAllServantsAttendance,
  });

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
    f = RecordAttendanceFixture()
      ..rosterPersons = [RecordAttendanceFixture.rosterPerson('p1')]
      ..markAttendanceRecord = RecordAttendanceFixture.makeRecord('p1');
    addTearDown(f.dispose);
  });
  tearDown(defaultTearDown);

  RecordAttendanceLoaded loaded(RecordAttendanceCubit cubit) =>
      cubit.state as RecordAttendanceLoaded;

  Future<void> toggleFirstPersonAttendance(RecordAttendanceCubit cubit) =>
      cubit.toggleAttendance(loaded(cubit).entries.first);

  void verifyNothingMarked() => verifyNever(
    () => f.dao.markAttendance(
      meetingId: any(named: 'meetingId'),
      personId: any(named: 'personId'),
      datetime: any(named: 'datetime'),
      asServant: any(named: 'asServant'),
    ),
  );

  group('a servant who cannot record the shown audience', () {
    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'cannot mark a person',
      setUp: () => f.user = recordsNobody,
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await toggleFirstPersonAttendance(cubit);
      },
      verify: (cubit) {
        expect(loaded(cubit).mode.canRecordAttendance, isFalse);
        expect(loaded(cubit).entries.single.attended, isFalse);
        verifyNothingMarked();
      },
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'cannot switch attendance recording on for an old day',
      setUp: () => f.user = recordsNobody,
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeOldDayEditing(isOn: true);
        await toggleFirstPersonAttendance(cubit);
      },
      verify: (cubit) {
        expect(loaded(cubit).mode.canRecordAttendance, isFalse);
        verifyNothingMarked();
      },
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'still only views an old day once the right arrives after trying to '
      'switch editing on',
      setUp: () => f.user = recordsNobody,
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeOldDayEditing(isOn: true);
        await f.refreshUser(recordsPersons);
      },
      verify: (cubit) =>
          expect(loaded(cubit).mode, AttendanceRecordingMode.viewingOldDay),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'views a servants meeting while holding only the persons right',
      setUp: () => f
        ..meeting = RecordAttendanceFixture.makeMeeting(
          audience: MeetingAudience.onlyServants,
        )
        ..user = recordsPersons,
      build: () => f.createCubit(),
      verify: (cubit) =>
          expect(loaded(cubit).mode.canRecordAttendance, isFalse),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'views a persons meeting while holding only the servants right',
      setUp: () => f.user = recordsServants,
      build: () => f.createCubit(),
      verify: (cubit) =>
          expect(loaded(cubit).mode.canRecordAttendance, isFalse),
    );
  });

  group('a servant who can record the shown audience', () {
    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'can still mark a person exactly 7 days ago',
      setUp: () => f.user = recordsPersons,
      build: () => f.createCubit(initialDate: sevenDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await toggleFirstPersonAttendance(cubit);
      },
      verify: (cubit) => expect(loaded(cubit).entries.single.attended, isTrue),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'starts view-only 8 days ago',
      setUp: () => f.user = recordsPersons,
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await toggleFirstPersonAttendance(cubit);
      },
      verify: (cubit) {
        expect(loaded(cubit).mode, AttendanceRecordingMode.viewingOldDay);
        expect(loaded(cubit).entries.single.attended, isFalse);
        verifyNothingMarked();
      },
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'counts the days since the meeting in Cairo, not in UTC',
      setUp: () => f.user = recordsPersons,
      build: () => f.createCubit(
        initialDate: eightDaysAgo,
        clock: Clock.fixed(DateTime.utc(2026, 7, 1, 22)),
      ),
      verify: (cubit) =>
          expect(loaded(cubit).mode, AttendanceRecordingMode.viewingOldDay),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'marks a person on an old day after switching editing on',
      setUp: () => f.user = recordsPersons,
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeOldDayEditing(isOn: true);
        await toggleFirstPersonAttendance(cubit);
      },
      verify: (cubit) => expect(loaded(cubit).entries.single.attended, isTrue),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'picking an old day turns editing off',
      setUp: () => f.user = recordsPersons,
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await f.pickDay(cubit, eightDaysAgo, records: const []);
      },
      verify: (cubit) =>
          expect(loaded(cubit).mode.canRecordAttendance, isFalse),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'picking a recent day from an old one lets attendance be recorded again',
      setUp: () => f.user = recordsPersons,
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await f.pickDay(cubit, today, records: const []);
      },
      verify: (cubit) => expect(loaded(cubit).mode.canRecordAttendance, isTrue),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'has to switch editing on again for another old day',
      setUp: () => f.user = recordsPersons,
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeOldDayEditing(isOn: true);
        await f.pickDay(cubit, nineDaysAgo, records: const []);
      },
      verify: (cubit) =>
          expect(loaded(cubit).mode, AttendanceRecordingMode.viewingOldDay),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'has to switch editing on again for another meeting on the same old day',
      setUp: () => f.user = recordsPersons,
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeOldDayEditing(isOn: true);
        withClock(
          RecordAttendanceFixture.clockOnToday,
          () => cubit.switchMeeting(
            RecordAttendanceFixture.makeMeeting(
              id: RecordAttendanceFixture.otherMeetingId,
            ),
          ),
        );
        await pumpEventQueue();
      },
      verify: (cubit) =>
          expect(loaded(cubit).mode, AttendanceRecordingMode.viewingOldDay),
    );
  });

  blocTest<RecordAttendanceCubit, RecordAttendanceState>(
    'the attendance time picked on a view-only day is not saved',
    setUp: () => f.attendanceRecords = [
      RecordAttendanceFixture.makeRecord('p1'),
    ],
    build: () => f.createCubit(initialDate: eightDaysAgo),
    act: (cubit) async {
      final attended = await RecordAttendanceFixture.attendedRoster(cubit);
      await cubit.updateEntryAttendanceTime(
        attended.entries.first,
        const TimeOfDay(hour: 9, minute: 0),
      );
    },
    verify: (cubit) {
      expect(
        loaded(cubit).entries.single.attendanceTime,
        f.attendanceRecords.single.datetime,
      );
      verifyNever(
        () => f.dao.updateAttendanceTime(
          attendanceRecordId: any(named: 'attendanceRecordId'),
          datetime: any(named: 'datetime'),
        ),
      );
    },
  );

  group('the record rights change while the roster is open', () {
    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'losing the right turns the roster view-only',
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await f.refreshUser(recordsNobody);
        await toggleFirstPersonAttendance(cubit);
      },
      verify: (cubit) {
        expect(loaded(cubit).mode, AttendanceRecordingMode.withoutRight);
        verifyNothingMarked();
      },
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'losing the right ends the editing of an old day, even once it is back',
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeOldDayEditing(isOn: true);
        await f.refreshUser(recordsNobody);
        await f.refreshUser(recordsPersons);
      },
      verify: (cubit) =>
          expect(loaded(cubit).mode, AttendanceRecordingMode.viewingOldDay),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'gaining the right lets the servant mark a person',
      setUp: () => f.user = null,
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await f.refreshUser(recordsPersons);
        await toggleFirstPersonAttendance(cubit);
      },
      verify: (cubit) => expect(loaded(cubit).entries.single.attended, isTrue),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'an unrelated change to the user keeps the editing switched on for an '
      'old day',
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeOldDayEditing(isOn: true);
        await f.refreshUser(recordsPersons.copyWith(name: 'Renamed'));
      },
      verify: (cubit) => expect(loaded(cubit).mode.canRecordAttendance, isTrue),
    );

    final roster = [
      RecordAttendanceFixture.rosterPerson('p1'),
      MeetingRosterEntry(
        asServant: true,
        person: Person(id: 's1', name: 'Servant s1'),
        attendanceRecord: null,
        personAttendanceAnalysis: null,
      ),
    ];

    void seedPersonAndServant() => f
      ..meeting = RecordAttendanceFixture.makeMeeting(
        audience: MeetingAudience.personsAndServants,
      )
      ..user = recordsBoth
      ..rosterPersons = roster;

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'losing the servants right while viewing the servants returns to the '
      'persons',
      setUp: seedPersonAndServant,
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.toggleAudience();
        await f.refreshUser(recordsPersons);
      },
      verify: (cubit) {
        expect(loaded(cubit).entries.map((e) => e.person.id), ['p1']);
        expect(loaded(cubit).mode.canRecordAttendance, isTrue);
      },
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'losing the servants right while picking a time saves no time',
      setUp: () {
        seedPersonAndServant();
        f.attendanceRecords = [
          RecordAttendanceFixture.makeRecord('s1', asServant: true),
        ];
      },
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        final attended = RecordAttendanceFixture.attendedRoster(cubit);
        cubit.toggleAudience();
        final servant = (await attended).entries.single;
        await f.refreshUser(recordsPersons);
        await cubit.updateEntryAttendanceTime(
          servant,
          const TimeOfDay(hour: 9, minute: 0),
        );
      },
      verify: (cubit) {
        expect(loaded(cubit).entries.map((e) => e.person.id), ['p1']);
        verifyNever(
          () => f.dao.updateAttendanceTime(
            attendanceRecordId: any(named: 'attendanceRecordId'),
            datetime: any(named: 'datetime'),
          ),
        );
      },
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'an unrelated change to the user keeps showing the servants',
      setUp: seedPersonAndServant,
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.toggleAudience();
        await f.refreshUser(recordsBoth.copyWith(name: 'Renamed'));
      },
      verify: (cubit) =>
          expect(loaded(cubit).entries.map((e) => e.person.id), ['s1']),
    );
  });

  blocTest<RecordAttendanceCubit, RecordAttendanceState>(
    'a picked old day is view-only before its records arrive',
    setUp: () =>
        when(
          () => f.dao.getAttendanceAnalyses(
            meeting: any(named: 'meeting'),
            range: any(named: 'range'),
            asServant: any(named: 'asServant'),
          ),
        ).thenAnswer(
          (_) => Completer<List<PersonMeetingAttendanceAnalysis>>().future,
        ),
    build: () => f.createCubit(),
    act: (cubit) async {
      await RecordAttendanceFixture.readyRoster(cubit);
      await pumpEventQueue();
      withClock(
        RecordAttendanceFixture.clockOnToday,
        () => cubit.selectDate(eightDaysAgo),
      );
    },
    verify: (cubit) {
      expect(loaded(cubit).selectedDate, eightDaysAgo);
      expect(loaded(cubit).mode, AttendanceRecordingMode.viewingOldDay);
      expect(loaded(cubit).haveDayRecordsArrived, isFalse);
    },
  );
}
