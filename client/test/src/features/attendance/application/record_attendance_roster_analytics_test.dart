import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/attendance/application/attendance_grouping.dart';
import 'package:church_admin/src/features/attendance/application/attendance_presence_filter.dart';
import 'package:church_admin/src/features/attendance/application/attendance_sorting.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/application/sorting_direction.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_recording_mode.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;
import 'package:mocktail/mocktail.dart';

import '../../../utils.dart';
import '../support/record_attendance_fixture.dart';

void main() {
  group('RecordAttendanceCubit roster analytics', () {
    const phoneQuery = '0100';
    const nameSortType = 'name';
    const attendanceTimeSortType = 'attendanceTime';
    const nameQuery = 'mina';
    final otherMeeting = RecordAttendanceFixture.makeMeeting(
      id: RecordAttendanceFixture.otherMeetingId,
    );
    const personId = 'p1';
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

    RecordAttendanceCubit buildSearchCubit() =>
        f.fakeTime.run((_) => f.createCubit());

    setUp(() {
      f = RecordAttendanceFixture()
        ..rosterPersons = [RecordAttendanceFixture.rosterPerson(personId)];
      addTearDown(f.dispose);
    });
    tearDown(defaultTearDown);

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'a settled roster search is tracked by its length and phone shape',
      build: buildSearchCubit,
      act: (cubit) => f.typeSearchUntilSettled(cubit, [phoneQuery]),
      verify: (_) =>
          expect(f.analytics.trackedEventsOf<AttendanceSearchRun>(), [
            isA<AttendanceSearchRun>()
                .having(
                  (event) => event.meetingProperties,
                  'meetingProperties',
                  f.meetingProperties,
                )
                .having(
                  (event) => event.queryLength,
                  'queryLength',
                  phoneQuery.length,
                )
                .having((event) => event.isPhoneQuery, 'isPhoneQuery', isTrue)
                .having((event) => event.resultCount, 'resultCount', 0),
          ]),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'a roster search by name is not tracked as a phone search',
      build: buildSearchCubit,
      act: (cubit) => f.typeSearchUntilSettled(cubit, [nameQuery]),
      verify: (_) => expect(
        f.analytics.trackedEventsOf<AttendanceSearchRun>(),
        [
          isA<AttendanceSearchRun>().having(
            (event) => event.isPhoneQuery,
            'isPhoneQuery',
            isFalse,
          ),
        ],
      ),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'a roster search is not tracked while it is still being typed',
      build: buildSearchCubit,
      act: (cubit) => f.typeSearchUntilSettled(cubit, ['m', 'mi']),
      verify: (_) => expect(
        f.analytics.trackedEventsOf<AttendanceSearchRun>(),
        hasLength(1),
      ),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'choosing the active sort again is tracked as reversing it',
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeSorting(AttendanceSorting.byName().withReversedDirection());
      },
      verify: (_) =>
          expect(f.analytics.trackedEventsOf<AttendanceSortReverse>(), [
            isA<AttendanceSortReverse>()
                .having(
                  (event) => event.meetingProperties,
                  'meetingProperties',
                  f.meetingProperties,
                )
                .having((event) => event.sortType, 'sortType', nameSortType)
                .having(
                  (event) => event.sortDirection,
                  'sortDirection',
                  SortingDirection.descending,
                ),
          ]),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'choosing another sort is tracked as changing it',
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeSorting(AttendanceSorting.byAttendanceTime());
      },
      verify: (_) => expect(
        f.analytics.trackedEventsOf<AttendanceSortChange>(),
        [
          isA<AttendanceSortChange>().having(
            (event) => event.sortType,
            'sortType',
            attendanceTimeSortType,
          ),
        ],
      ),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'tapping the active presence filter is tracked as resetting it',
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit
          ..togglePresenceFilter(AttendancePresenceFilter.absent)
          ..togglePresenceFilter(AttendancePresenceFilter.absent);
      },
      verify: (_) => expect(
        f.analytics.trackedEventsOf<AttendancePresenceFilterChange>().map(
          (event) => event.isReset,
        ),
        [false, true],
      ),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'tapping the presence filter already shown is not tracked',
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.togglePresenceFilter(AttendancePresenceFilter.all);
      },
      verify: (_) => expect(f.analytics.trackedEvents, isEmpty),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'switching meetings is tracked once, from the meeting left',
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        withClock(
          RecordAttendanceFixture.clockOnToday,
          () => cubit.switchMeeting(otherMeeting),
        );
        await RecordAttendanceFixture.readyRoster(cubit);
      },
      verify: (_) => expect(f.analytics.trackedEvents, [
        isA<AttendanceMeetingSwitch>().having(
          (event) => event.fromMeetingId,
          'fromMeetingId',
          f.meeting.id,
        ),
      ]),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'changing the grouping is tracked with the grouping chosen',
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeGrouping(AttendanceGrouping.none);
      },
      verify: (_) => expect(
        f.analytics.trackedEventsOf<AttendanceGroupingToggle>(),
        [
          isA<AttendanceGroupingToggle>().having(
            (event) => event.grouping,
            'grouping',
            AttendanceGrouping.none,
          ),
        ],
      ),
    );

    group('the audience shown', () {
      setUp(
        () => f
          ..meeting = RecordAttendanceFixture.makeMeeting(
            audience: MeetingAudience.personsAndServants,
          )
          ..user = RecordAttendanceFixture.userWithBothRecordRights(),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'is tracked when the servant switches it',
        build: () => f.createCubit(),
        act: (cubit) async {
          await RecordAttendanceFixture.readyRoster(cubit);
          cubit.toggleAudience();
        },
        verify: (_) => expect(
          f.analytics.trackedEventsOf<AttendanceAudienceViewToggle>(),
          [
            isA<AttendanceAudienceViewToggle>().having(
              (event) => event.properties,
              'properties',
              AttendanceAudienceViewToggle(
                f.meeting,
                AttendanceRosterAudienceView.servants,
              ).properties,
            ),
          ],
        ),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'is not tracked as switched when losing a right changes it',
        build: () => f.createCubit(),
        act: (cubit) async {
          await RecordAttendanceFixture.readyRoster(cubit);
          cubit.toggleAudience();
          await f.refreshUser(
            RecordAttendanceFixture.userWithPersonsOnlyRecordRights(),
          );
        },
        verify: (cubit) {
          expect(
            (cubit.state as RecordAttendanceLoaded).audienceView,
            AttendanceRosterAudienceView.persons,
          );
          expect(
            f.analytics.trackedEventsOf<AttendanceAudienceViewToggle>(),
            hasLength(1),
          );
        },
      );
    });

    group('a view-only roster', () {
      final eightDaysAgo = DateTime(2026, 6, 24);
      final withoutRights = RecordAttendanceFixture.userWithoutRecordRights();
      List<(AttendanceRecordingMode, int)> trackedShows() => [
        for (final AttendanceViewOnlyShow(:reason, :daysAgo)
            in f.analytics.trackedEventsOf<AttendanceViewOnlyShow>())
          (reason, daysAgo),
      ];

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'is tracked once when a servant without the right opens it',
        setUp: () => f.user = withoutRights,
        build: () => f.createCubit(),
        act: (cubit) async {
          await RecordAttendanceFixture.readyRoster(cubit);
          cubit.changeGrouping(AttendanceGrouping.none);
        },
        verify: (_) => expect(trackedShows(), [
          (AttendanceRecordingMode.withoutRight, 0),
        ]),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'is tracked each time an old day is picked',
        build: () => f.createCubit(),
        act: (cubit) async {
          await RecordAttendanceFixture.readyRoster(cubit);
          await f.pickDay(cubit, eightDaysAgo, records: const []);
          await f.pickDay(
            cubit,
            RecordAttendanceFixture.today,
            records: const [],
          );
          await f.pickDay(cubit, eightDaysAgo, records: const []);
        },
        verify: (_) => expect(trackedShows(), [
          (AttendanceRecordingMode.viewingOldDay, 8),
          (AttendanceRecordingMode.viewingOldDay, 8),
        ]),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'is not tracked again when the editing of its old day ends',
        build: () => f.createCubit(initialDate: eightDaysAgo),
        act: (cubit) async {
          await RecordAttendanceFixture.readyRoster(cubit);
          cubit
            ..changeOldDayEditing(isOn: true)
            ..changeOldDayEditing(isOn: false);
        },
        verify: (_) => expect(trackedShows(), hasLength(1)),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'is not tracked while its persons cannot be loaded',
        setUp: () => when(
          () => f.dao.getMeetingRoster(
            meetingId: any(named: 'meetingId'),
            groupByStudyYear: any(named: 'groupByStudyYear'),
          ),
        ).thenAnswer((_) async => throw Exception('offline')),
        build: () => f.createCubit(initialDate: eightDaysAgo),
        act: (_) => pumpEventQueue(),
        verify: (cubit) {
          expect(
            (cubit.state as RecordAttendanceLoaded).rosterStatus,
            RosterStatus.error,
          );
          expect(trackedShows(), isEmpty);
        },
      );
    });

    group('switching the editing', () {
      List<(bool, int)> trackedToggles() => [
        for (final AttendanceOldDayEditingToggle(:isOn, :daysAgo)
            in f.analytics.trackedEventsOf<AttendanceOldDayEditingToggle>())
          (isOn, daysAgo),
      ];

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'of an old day on and off is tracked with how long ago the day is',
        build: () => f.createCubit(initialDate: DateTime(2026, 6, 24)),
        act: (cubit) async {
          await RecordAttendanceFixture.readyRoster(cubit);
          withClock(
            RecordAttendanceFixture.clockOnToday,
            () => cubit
              ..changeOldDayEditing(isOn: true)
              ..changeOldDayEditing(isOn: false),
          );
        },
        verify: (_) => expect(trackedToggles(), [(true, 8), (false, 8)]),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'of a recent day is not tracked, because nothing changes',
        build: () => f.createCubit(),
        act: (cubit) async {
          await RecordAttendanceFixture.readyRoster(cubit);
          cubit.changeOldDayEditing(isOn: true);
        },
        verify: (_) => expect(trackedToggles(), isEmpty),
      );
    });
  });
}
