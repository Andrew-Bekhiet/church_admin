import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/attendance/application/attendance_presence_filter.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:mocktail/mocktail.dart';

import '../../../utils.dart';
import '../support/record_attendance_fixture.dart';
import '../support/roster_sections_fixtures.dart';

void main() {
  group('the marks of a servant of two study years', () {
    final third = StudyYear(order: 3, name: 'ثالثة ابتدائي');
    final fourth = StudyYear(order: 4, name: 'رابعة ابتدائي');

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
        ..meeting = RecordAttendanceFixture.makeMeeting(
          audience: MeetingAudience.onlyServants,
        )
        ..user = RecordAttendanceFixture.userWithBothRecordRights();
      addTearDown(f.dispose);
    });
    tearDown(defaultTearDown);

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'marking a servant of two study years present shows them present under '
      'both, and counts them once',
      setUp: () {
        final marina = RosterSectionsFixtures.makeServantEntry(
          'مارينا',
          serves: [third, fourth],
        );
        f
          ..rosterPersons = [
            marina,
            RosterSectionsFixtures.makeServantEntry('بيتر', serves: [fourth]),
          ]
          ..markAttendanceRecord =
              RosterSectionsFixtures.makeAttendanceRecordOf(
                marina,
              );
      },
      build: () => f.createCubit(),
      act: (cubit) async {
        final ready = await RecordAttendanceFixture.readyRoster(cubit);
        f.attendanceController.add(const []);
        await pumpEventQueue();

        await cubit.toggleAttendance(ready.sections.last.entries.last);
      },
      verify: (cubit) {
        expect(RosterSectionsFixtures.summarizeSectionAttendance(cubit), [
          [third.name, ('مارينا', present: true)],
          [
            fourth.name,
            ('بيتر', present: false),
            ('مارينا', present: true),
          ],
        ]);
        expect(
          (
            RosterSectionsFixtures.loadedStateOf(cubit).presentCount,
            RosterSectionsFixtures.loadedStateOf(cubit).eligibleCount,
          ),
          (1, 2),
        );
        expect(
          RosterSectionsFixtures.loadedStateOf(cubit).sections
              .map((section) => section.presentCount),
          [1, 1],
        );
      },
    );

    group('with a servant of two study years present', () {
      late MeetingRosterEntry marina;

      setUp(() {
        marina = RosterSectionsFixtures.makeServantEntry(
          'مارينا',
          serves: [third, fourth],
        );
        f
          ..rosterPersons = [
            marina,
            RosterSectionsFixtures.makeServantEntry('بيتر', serves: [fourth]),
          ]
          ..attendanceRecords = [
            RosterSectionsFixtures.makeAttendanceRecordOf(marina),
          ]
          ..unmarkAttendanceRecord =
              RosterSectionsFixtures.makeAttendanceRecordOf(
                marina,
              )
          ..markAttendanceRecord =
              RosterSectionsFixtures.makeAttendanceRecordOf(
                marina,
              );
      });

      final nobodyPresent = [
        [third.name, ('مارينا', present: false)],
        [
          fourth.name,
          ('بيتر', present: false),
          ('مارينا', present: false),
        ],
      ];

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'taking the mark back under one study year takes it back under both',
        build: () => f.createCubit(),
        act: (cubit) async {
          await RosterSectionsFixtures.waitUntilSomeoneIsPresent(cubit);

          await cubit.toggleAttendance(
            RosterSectionsFixtures.loadedStateOf(cubit)
                .sections
                .first
                .entries
                .single,
          );
        },
        verify: (cubit) => expect(
          RosterSectionsFixtures.summarizeSectionAttendance(cubit),
          nobodyPresent,
        ),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'undoing a removed mark brings it back under both study years',
        build: () => f.createCubit(),
        act: (cubit) async {
          await RosterSectionsFixtures.waitUntilSomeoneIsPresent(cubit);
          await cubit.toggleAttendance(
            RosterSectionsFixtures.loadedStateOf(cubit)
                .sections
                .first
                .entries
                .single,
          );
          f.attendanceController.add(const []);
          when(
            () => f.dao.markAttendance(
              meetingId: any(named: 'meetingId'),
              personId: any(named: 'personId'),
              datetime: any(named: 'datetime'),
              asServant: any(named: 'asServant'),
            ),
          ).thenAnswer((_) async {
            f.attendanceController.add([
              RosterSectionsFixtures.makeAttendanceRecordOf(marina),
            ]);

            return RosterSectionsFixtures.makeAttendanceRecordOf(marina);
          });

          final marked = RosterSectionsFixtures.waitUntilSomeoneIsPresent(
            cubit,
          );
          f.presenter.undoLast();
          await marked;
        },
        verify: (cubit) =>
            expect(RosterSectionsFixtures.summarizeSectionAttendance(cubit), [
              [third.name, ('مارينا', present: true)],
              [
                fourth.name,
                ('بيتر', present: false),
                ('مارينا', present: true),
              ],
            ]),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'changing their attendance time changes it under both study years',
        setUp: () =>
            when(
              () => f.dao.updateAttendanceTime(
                attendanceRecordId: any(named: 'attendanceRecordId'),
                datetime: any(named: 'datetime'),
              ),
            ).thenAnswer(
              (_) async =>
                  RosterSectionsFixtures.makeAttendanceRecordOf(marina),
            ),
        build: () => f.createCubit(),
        act: (cubit) async {
          await RosterSectionsFixtures.waitUntilSomeoneIsPresent(cubit);

          await withClock(
            Clock.fixed(DateTime(2026, 7, 2, 12)),
            () => cubit.updateEntryAttendanceTime(
              RosterSectionsFixtures.loadedStateOf(cubit)
                  .sections
                  .first
                  .entries
                  .single,
              const TimeOfDay(hour: 9, minute: 0),
            ),
          );
        },
        verify: (cubit) => expect(
          [
            for (final section in RosterSectionsFixtures.loadedStateOf(
              cubit,
            ).sections)
              for (final entry in section.entries)
                if (entry.attended) entry.attendanceTime,
          ],
          [DateTime(2026, 7, 2, 9), DateTime(2026, 7, 2, 9)],
        ),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'showing only the present keeps them under both study years',
        build: () => f.createCubit(),
        act: (cubit) async {
          await RosterSectionsFixtures.waitUntilSomeoneIsPresent(cubit);
          cubit.togglePresenceFilter(AttendancePresenceFilter.present);
        },
        verify: (cubit) =>
            expect(RosterSectionsFixtures.summarizeSectionAttendance(cubit), [
              [third.name, ('مارينا', present: true)],
              [fourth.name, ('مارينا', present: true)],
            ]),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'showing only the absent leaves them out of both study years',
        build: () => f.createCubit(),
        act: (cubit) async {
          await RosterSectionsFixtures.waitUntilSomeoneIsPresent(cubit);
          cubit.togglePresenceFilter(AttendancePresenceFilter.absent);
        },
        verify: (cubit) =>
            expect(RosterSectionsFixtures.summarizeSectionAttendance(cubit), [
              [fourth.name, ('بيتر', present: false)],
            ]),
      );
    });
  });
}
