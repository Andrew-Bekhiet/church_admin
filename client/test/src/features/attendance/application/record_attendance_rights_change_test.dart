import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_recording_mode.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange, TimeOfDay;
import 'package:mocktail/mocktail.dart';

import '../../../utils.dart';
import '../support/record_attendance_fixture.dart';

void main() {
  final eightDaysAgo = DateTime(2026, 6, 24);
  final recordsPersons =
      RecordAttendanceFixture.userWithPersonsOnlyRecordRights();
  final recordsNobody = RecordAttendanceFixture.userWithoutRecordRights();
  final recordsBoth = RecordAttendanceFixture.userWithBothRecordRights();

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
}
