import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_recording_mode.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;
import 'package:mocktail/mocktail.dart';

import '../../../utils.dart';
import '../support/record_attendance_fixture.dart';

void main() {
  final oldDay = DateTime(2026, 6, 24);
  final markedToday = RecordAttendanceFixture.makeRecord('p1', id: 'today');
  final recordsNobody = RecordAttendanceFixture.userWithoutRecordRights();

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
      ..markAttendanceRecord = markedToday
      ..unmarkAttendanceRecord = markedToday;
    addTearDown(f.dispose);
  });
  tearDown(defaultTearDown);

  RecordAttendanceLoaded loaded(RecordAttendanceCubit cubit) =>
      cubit.state as RecordAttendanceLoaded;

  Future<void> toggleFirstPersonAttendance(RecordAttendanceCubit cubit) =>
      cubit.toggleAttendance(loaded(cubit).entries.first);

  void verifyTodaysMarkTakenBack() => verify(
    () => f.dao.unmarkAttendance(attendanceRecordId: markedToday.id),
  );

  void verifyNothingTakenBack() => verifyNever(
    () => f.dao.unmarkAttendance(
      attendanceRecordId: any(named: 'attendanceRecordId'),
    ),
  );

  blocTest<RecordAttendanceCubit, RecordAttendanceState>(
    'a mark made today is taken back while a view-only day is shown, whose own '
    'marks stay',
    build: () => f.createCubit(),
    act: (cubit) async {
      await RecordAttendanceFixture.readyRoster(cubit);
      await toggleFirstPersonAttendance(cubit);
      await f.pickDay(
        cubit,
        oldDay,
        records: [
          AttendanceRecord(
            id: 'old-day',
            meetingId: f.meeting.id,
            personId: 'p1',
            datetime: oldDay.add(const Duration(hours: 10)),
            asServant: false,
          ),
        ],
      );
      f.presenter.undoLast();
      await pumpEventQueue();
    },
    verify: (cubit) {
      verifyTodaysMarkTakenBack();
      expect(loaded(cubit).entries.single.attendance?.id, 'old-day');
    },
  );

  blocTest<RecordAttendanceCubit, RecordAttendanceState>(
    'a mark is taken back while showing a meeting the servant cannot record',
    setUp: () => f.user = RecordAttendanceFixture.userRecordingPersonsOf(
      RecordAttendanceFixture.serviceId,
    ),
    build: () => f.createCubit(),
    act: (cubit) async {
      await RecordAttendanceFixture.readyRoster(cubit);
      await toggleFirstPersonAttendance(cubit);
      withClock(
        RecordAttendanceFixture.clockOnToday,
        () => cubit.switchMeeting(
          RecordAttendanceFixture.makeMeeting(
            id: RecordAttendanceFixture.otherMeetingId,
            serviceId: 'other-service',
          ),
        ),
      );
      await pumpEventQueue();
      f.presenter.undoLast();
    },
    verify: (cubit) {
      expect(loaded(cubit).mode, AttendanceRecordingMode.withoutRight);
      verifyTodaysMarkTakenBack();
    },
  );

  blocTest<RecordAttendanceCubit, RecordAttendanceState>(
    'a mark is not taken back once the servant lost the right to record it',
    build: () => f.createCubit(),
    act: (cubit) async {
      await RecordAttendanceFixture.readyRoster(cubit);
      await toggleFirstPersonAttendance(cubit);
      await f.refreshUser(recordsNobody);
      f.presenter.undoLast();
    },
    verify: (_) {
      verifyNothingTakenBack();
      expect(f.presenter.shownErrors, hasLength(1));
    },
  );

  group('a mark that finishes saving late', () {
    late Completer<AttendanceRecord> saved;

    setUp(() {
      saved = Completer();
      when(
        () => f.dao.markAttendance(
          meetingId: any(named: 'meetingId'),
          personId: any(named: 'personId'),
          datetime: any(named: 'datetime'),
          asServant: any(named: 'asServant'),
        ),
      ).thenAnswer((_) => saved.future);
    });

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'offers its undo on the old day opened meanwhile, without marking it',
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        final marking = toggleFirstPersonAttendance(cubit);
        await f.pickDay(cubit, oldDay, records: const []);
        saved.complete(markedToday);
        await marking;
      },
      verify: (cubit) {
        expect(f.presenter.hasOfferedUndo, isTrue);
        expect(loaded(cubit).entries.single.attended, isFalse);
      },
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'offers no undo when the servant lost the right meanwhile',
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        final marking = toggleFirstPersonAttendance(cubit);
        await f.refreshUser(recordsNobody);
        saved.complete(markedToday);
        await marking;
      },
      verify: (_) => expect(f.presenter.hasOfferedUndo, isFalse),
    );
  });
}
