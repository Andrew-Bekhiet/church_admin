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

  Future<void> pickDayWithNoRecords(
    RecordAttendanceCubit cubit,
    DateTime day,
  ) async {
    withClock(
      RecordAttendanceFixture.clockOnToday,
      () => cubit.selectDate(day),
    );
    f.attendanceController.add(const []);
    await pumpEventQueue();
  }

  Future<void> markFirstPerson(RecordAttendanceCubit cubit) =>
      cubit.toggleAttendance(loaded(cubit).entries.first);

  void verifyNothingMarked() => verifyNever(
    () => f.dao.markAttendance(
      meetingId: any(named: 'meetingId'),
      personId: any(named: 'personId'),
      datetime: any(named: 'datetime'),
      asServant: any(named: 'asServant'),
    ),
  );

  void verifyNothingUnmarked() => verifyNever(
    () => f.dao.unmarkAttendance(
      attendanceRecordId: any(named: 'attendanceRecordId'),
    ),
  );

  group('a servant who cannot record the shown audience', () {
    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'cannot mark a person',
      setUp: () => f.user = recordsNobody,
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await markFirstPerson(cubit);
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
        await markFirstPerson(cubit);
      },
      verify: (cubit) {
        expect(loaded(cubit).mode.canRecordAttendance, isFalse);
        verifyNothingMarked();
      },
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
      build: () => f.createCubit(initialDate: sevenDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await markFirstPerson(cubit);
      },
      verify: (cubit) => expect(loaded(cubit).entries.single.attended, isTrue),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'starts view-only 8 days ago',
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await markFirstPerson(cubit);
      },
      verify: (cubit) {
        expect(loaded(cubit).mode, AttendanceRecordingMode.viewingOldDay);
        expect(loaded(cubit).entries.single.attended, isFalse);
        verifyNothingMarked();
      },
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'counts the days since the meeting in Cairo, not in UTC',
      build: () => f.createCubit(
        initialDate: eightDaysAgo,
        clock: Clock.fixed(DateTime.utc(2026, 7, 1, 22)),
      ),
      verify: (cubit) =>
          expect(loaded(cubit).mode, AttendanceRecordingMode.viewingOldDay),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'marks a person on an old day after switching editing on',
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeOldDayEditing(isOn: true);
        await markFirstPerson(cubit);
      },
      verify: (cubit) => expect(loaded(cubit).entries.single.attended, isTrue),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'picking an old day turns editing off',
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await pickDayWithNoRecords(cubit, eightDaysAgo);
      },
      verify: (cubit) =>
          expect(loaded(cubit).mode.canRecordAttendance, isFalse),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'picking a recent day from an old one turns editing back on',
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await pickDayWithNoRecords(cubit, today);
      },
      verify: (cubit) => expect(loaded(cubit).mode.canRecordAttendance, isTrue),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'has to switch editing on again for another old day',
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeOldDayEditing(isOn: true);
        await pickDayWithNoRecords(cubit, nineDaysAgo);
      },
      verify: (cubit) =>
          expect(loaded(cubit).mode, AttendanceRecordingMode.viewingOldDay),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'has to switch editing on again for another meeting on the same old day',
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
        await markFirstPerson(cubit);
      },
      verify: (cubit) {
        expect(loaded(cubit).mode, AttendanceRecordingMode.withoutRight);
        verifyNothingMarked();
      },
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'losing the right also ends the editing switched on for an old day',
      build: () => f.createCubit(initialDate: eightDaysAgo),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeOldDayEditing(isOn: true);
        await f.refreshUser(recordsNobody);
      },
      verify: (cubit) =>
          expect(loaded(cubit).mode.canRecordAttendance, isFalse),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'gaining the right lets the servant mark a person',
      setUp: () => f.user = null,
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await f.refreshUser(recordsPersons);
        await markFirstPerson(cubit);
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

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'losing the servants right while viewing the servants returns to the '
      'persons',
      setUp: () => f
        ..meeting = RecordAttendanceFixture.makeMeeting(
          audience: MeetingAudience.personsAndServants,
        )
        ..user = recordsBoth
        ..rosterPersons = roster,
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
      'an unrelated change to the user keeps showing the servants',
      setUp: () => f
        ..meeting = RecordAttendanceFixture.makeMeeting(
          audience: MeetingAudience.personsAndServants,
        )
        ..user = recordsBoth
        ..rosterPersons = roster,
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

  group('undo', () {
    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'writes nothing once the roster is view-only',
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        await markFirstPerson(cubit);
        await pickDayWithNoRecords(cubit, eightDaysAgo);
        f.presenter.undoLast();
      },
      verify: (_) {
        verifyNothingUnmarked();
        expect(f.presenter.shownErrors, hasLength(1));
      },
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'is not offered for a mark that finishes saving after the roster became '
      'view-only',
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        final saved = Completer<AttendanceRecord>();
        when(
          () => f.dao.markAttendance(
            meetingId: any(named: 'meetingId'),
            personId: any(named: 'personId'),
            datetime: any(named: 'datetime'),
            asServant: any(named: 'asServant'),
          ),
        ).thenAnswer((_) => saved.future);

        final marking = markFirstPerson(cubit);
        await pickDayWithNoRecords(cubit, eightDaysAgo);
        saved.complete(RecordAttendanceFixture.makeRecord('p1'));
        await marking;
      },
      verify: (cubit) {
        expect(f.presenter.hasOfferedUndo, isFalse);
        expect(loaded(cubit).entries.single.attended, isFalse);
      },
    );
  });
}
