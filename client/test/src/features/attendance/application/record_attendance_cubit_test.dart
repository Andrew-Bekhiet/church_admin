import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/attendance/application/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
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

    group('initial load', () {
      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'emits Loaded with ready roster after getMeetingRoster resolves',
        build: () => f.createCubit(),
        expect: () => [
          isA<RecordAttendanceLoaded>().having(
            (s) => s.rosterStatus,
            'rosterStatus',
            RosterStatus.ready,
          ),
        ],
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'entries reflect live attendance subscription once records arrive',
        setUp: () {
          f
            ..rosterPersons = [RecordAttendanceFixture.rosterPerson('p1')]
            ..attendanceRecords = [RecordAttendanceFixture.makeRecord('p1')];
        },
        build: () => f.createCubit(),
        expect: () => [
          isA<RecordAttendanceLoaded>().having(
            (s) => s.rosterStatus,
            'rosterStatus',
            RosterStatus.ready,
          ),
          isA<RecordAttendanceLoaded>().having(
            (s) => s.entries.first.attended,
            'attended',
            true,
          ),
        ],
      );
    });

    group('toggleAudience', () {
      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'switching the audience shows the servants instead of the persons '
        'without reloading the roster',
        setUp: () {
          f
            ..meeting = RecordAttendanceFixture.makeMeeting(
              audience: MeetingAudience.personsAndServants,
            )
            ..user = RecordAttendanceFixture.userWithBothRecordRights()
            ..rosterPersons = [
              RecordAttendanceFixture.rosterPerson('p1'),
              MeetingRosterEntry(
                asServant: true,
                person: Person(id: 's1', name: 'Servant s1'),
                attendanceRecord: null,
                personAttendanceAnalysis: null,
              ),
            ];
        },
        build: () => f.createCubit(),
        act: (cubit) async {
          await RecordAttendanceFixture.readyRoster(cubit);
          cubit.toggleAudience();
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
          expect(state.audienceView, AttendanceRosterAudienceView.servants);
          expect(state.rosterStatus, RosterStatus.ready);
          expect(state.entries.map((e) => e.person.id), ['s1']);
        },
      );
    });

    group('changeStreakWindow', () {
      final narrowTrackRecord = PersonMeetingAttendanceAnalysis(
        personId: 'p1',
        meeting: RecordAttendanceFixture.makeMeeting(),
        asServant: false,
        heldDays: [DateTime(2026, 6, 25)],
        attendedDays: {DateTime(2026, 6, 25)},
      );
      final widerTrackRecord = PersonMeetingAttendanceAnalysis(
        personId: 'p1',
        meeting: RecordAttendanceFixture.makeMeeting(),
        asServant: false,
        heldDays: [DateTime(2026, 6, 4), DateTime(2026, 6, 25)],
        attendedDays: {DateTime(2026, 6, 25)},
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'a wider streak window refreshes the track record of each person',
        setUp: () {
          f.rosterPersons = [RecordAttendanceFixture.rosterPerson('p1')];
          when(
            () => f.dao.getAttendanceAnalyses(
              meeting: any(named: 'meeting'),
              range: any(named: 'range'),
              asServant: any(named: 'asServant'),
            ),
          ).thenAnswer((_) async => [narrowTrackRecord]);
          when(
            () => f.dao.getAttendanceAnalyses(
              meeting: any(named: 'meeting'),
              range: DateTimeRange(
                start: DateTime(2026, 6, 2),
                end: DateTime(2026, 7),
              ),
              asServant: any(named: 'asServant'),
            ),
          ).thenAnswer((_) async => [widerTrackRecord]);
        },
        build: () => f.createCubit(),
        act: (cubit) async {
          await cubit.stream.whereType<RecordAttendanceLoaded>().firstWhere(
            (s) => s.entries.firstOrNull?.personAttendanceAnalysis != null,
          );

          cubit.changeStreakWindow(30);
          await pumpEventQueue();
        },
        verify: (cubit) {
          final state = cubit.state as RecordAttendanceLoaded;
          expect(state.streakWindowDays, 30);
          expect(
            state.entries.first.personAttendanceAnalysis,
            widerTrackRecord,
          );
        },
      );
    });

    group('switchMeeting stale-guard', () {
      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'rapid switchMeeting applies only the latest roster',
        setUp: () {
          f.rosterPersons = [
            RecordAttendanceFixture.rosterPerson('p-original'),
          ];
        },
        build: () => f.createCubit(),
        act: (cubit) async {
          await cubit.stream.whereType<RecordAttendanceLoaded>().firstWhere(
            (s) => s.rosterStatus == RosterStatus.ready,
          );

          when(
            () => f.dao.getMeetingRoster(
              meetingId: 'meeting-2',
              groupByStudyYear: any(named: 'groupByStudyYear'),
            ),
          ).thenAnswer(
            (_) async => [RecordAttendanceFixture.rosterPerson('p-m2')],
          );

          when(
            () => f.dao.getMeetingRoster(
              meetingId: 'meeting-3',
              groupByStudyYear: any(named: 'groupByStudyYear'),
            ),
          ).thenAnswer(
            (_) async => [RecordAttendanceFixture.rosterPerson('p-m3')],
          );

          final settled = cubit.stream
              .whereType<RecordAttendanceLoaded>()
              .firstWhere((s) => s.rosterStatus == RosterStatus.ready);

          cubit
            ..switchMeeting(
              RecordAttendanceFixture.makeMeeting(id: 'meeting-2'),
            )
            ..switchMeeting(
              RecordAttendanceFixture.makeMeeting(id: 'meeting-3'),
            );
          await settled;
        },
        verify: (cubit) {
          final ids = (cubit.state as RecordAttendanceLoaded).entries
              .map((e) => e.person.id)
              .toList();
          expect(ids, isNot(contains('p-m2')));
          expect(ids, contains('p-m3'));
        },
      );
    });

    group('counts', () {
      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'presentCount and eligibleCount propagate into state',
        setUp: () {
          f
            ..rosterPersons = List.generate(
              10,
              (index) => RecordAttendanceFixture.rosterPerson('p${index + 1}'),
            )
            ..attendanceRecords = List.generate(
              3,
              (index) => RecordAttendanceFixture.makeRecord('p${index + 1}'),
            );
        },
        build: () => f.createCubit(),
        act: (cubit) async {
          await cubit.stream.whereType<RecordAttendanceLoaded>().firstWhere(
            (s) => s.presentCount != null && s.eligibleCount != null,
          );
        },
        verify: (cubit) {
          final state = cubit.state as RecordAttendanceLoaded;
          expect(state.presentCount, 3);
          expect(state.eligibleCount, 10);
        },
      );
    });

    group('roster search by phone', () {
      Future<void> searchOnceReady(
        RecordAttendanceCubit cubit,
        String query,
      ) async {
        await cubit.stream.whereType<RecordAttendanceLoaded>().firstWhere(
          (s) => s.rosterStatus == RosterStatus.ready,
        );

        final searched = cubit.stream
            .whereType<RecordAttendanceLoaded>()
            .firstWhere((s) => s.searchQuery == query);
        cubit.onSearch(query);
        await searched;
      }

      List<String> foundIds(RecordAttendanceCubit cubit) =>
          (cubit.state as RecordAttendanceLoaded).entries
              .map((e) => e.person.id)
              .toList();

      void arrangeRoster() => f.rosterPersons = [
        RecordAttendanceFixture.rosterPersonWithPhones('child', [
          '+201001234567',
          '+201227654321',
        ]),
        RecordAttendanceFixture.rosterPersonWithPhones('stranger', [
          '+201111111111',
          '+201555555555',
        ]),
      ];

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'a full national number finds only the person who has it',
        setUp: arrangeRoster,
        build: () => f.createCubit(),
        act: (cubit) => searchOnceReady(cubit, '01227654321'),
        verify: (cubit) => expect(foundIds(cubit), ['child']),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'a partially typed national number finds the person',
        setUp: arrangeRoster,
        build: () => f.createCubit(),
        act: (cubit) => searchOnceReady(cubit, '0100123'),
        verify: (cubit) => expect(foundIds(cubit), ['child']),
      );
    });
  });
}
