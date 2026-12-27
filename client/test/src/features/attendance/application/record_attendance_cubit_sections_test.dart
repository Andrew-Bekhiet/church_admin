import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';

import '../../../utils.dart';
import '../support/record_attendance_fixture.dart';

void main() {
  group('the grouped roster', () {
    final university = StudyYear(order: 14, name: 'ثانية جامعة');
    final third = StudyYear(order: 3, name: 'ثالثة ابتدائي');
    final fourth = StudyYear(order: 4, name: 'رابعة ابتدائي');

    late RecordAttendanceFixture f;

    MeetingRosterEntry servant(
      String name, {
      required List<StudyYear> serves,
      StudyYear? ownStudyYear,
    }) => MeetingRosterEntry(
      asServant: true,
      person: Person(id: name, name: name, studyYear: ownStudyYear),
      attendanceRecord: null,
      personAttendanceAnalysis: null,
      servedStudyYears: serves,
    );

    AttendanceRecord recordOf(MeetingRosterEntry servant) => AttendanceRecord(
      id: 'record of ${servant.person.id}',
      meetingId: f.meeting.id,
      personId: servant.person.id,
      datetime: DateTime(2026, 7, 2, 10),
      asServant: true,
    );

    RecordAttendanceLoaded loaded(RecordAttendanceCubit cubit) =>
        cubit.state as RecordAttendanceLoaded;

    List<List<Object>> titlesAndAttendanceOf(RecordAttendanceCubit cubit) => [
      for (final section in loaded(cubit).sections)
        [
          section.title,
          for (final entry in section.entries)
            (entry.person.name, present: entry.attended),
        ],
    ];

    Future<void> untilSomeoneIsPresent(RecordAttendanceCubit cubit) =>
        cubit.stream.whereType<RecordAttendanceLoaded>().firstWhere(
          (state) => state.entries.any((entry) => entry.attended),
        );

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
      'lists the servants of the whole service first, then a servant under '
      'every study year they serve',
      setUp: () => f.rosterPersons = [
        servant('مارينا', serves: [third, fourth], ownStudyYear: university),
        servant('بيتر', serves: [fourth]),
        servant('أبانوب', serves: const [], ownStudyYear: third),
      ],
      build: () => f.createCubit(),
      act: RecordAttendanceFixture.readyRoster,
      verify: (cubit) => expect(titlesAndAttendanceOf(cubit), [
        [
          WholeScope.service.servantsLabel,
          ('أبانوب', present: false),
        ],
        [third.name, ('مارينا', present: false)],
        [
          fourth.name,
          ('بيتر', present: false),
          ('مارينا', present: false),
        ],
      ]),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'orders the servants of a section by name, whatever their own study '
      'years are',
      setUp: () => f.rosterPersons = [
        servant('ب', serves: const [], ownStudyYear: third),
        servant('أ', serves: const [], ownStudyYear: university),
      ],
      build: () => f.createCubit(),
      act: RecordAttendanceFixture.readyRoster,
      verify: (cubit) => expect(titlesAndAttendanceOf(cubit), [
        [
          WholeScope.service.servantsLabel,
          ('أ', present: false),
          ('ب', present: false),
        ],
      ]),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'names the servants of a group after the group',
      setUp: () => f
        ..meeting = const Meeting(
          id: RecordAttendanceFixture.meetingId,
          name: 'اجتماع المجموعة',
          audience: MeetingAudience.onlyServants,
          isArchived: false,
          groupId: 'group-1',
        )
        ..rosterPersons = [servant('أبانوب', serves: const [])],
      build: () => f.createCubit(),
      act: RecordAttendanceFixture.readyRoster,
      verify: (cubit) => expect(titlesAndAttendanceOf(cubit), [
        [WholeScope.group.servantsLabel, ('أبانوب', present: false)],
      ]),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'marking a servant of two study years present shows them present under '
      'both, and counts them once',
      setUp: () {
        final marina = servant('مارينا', serves: [third, fourth]);
        f
          ..rosterPersons = [
            marina,
            servant('بيتر', serves: [fourth]),
          ]
          ..markAttendanceRecord = recordOf(marina);
      },
      build: () => f.createCubit(),
      act: (cubit) async {
        final ready = await RecordAttendanceFixture.readyRoster(cubit);

        await cubit.toggleAttendance(ready.sections.last.entries.last);
      },
      verify: (cubit) {
        expect(titlesAndAttendanceOf(cubit), [
          [third.name, ('مارينا', present: true)],
          [
            fourth.name,
            ('بيتر', present: false),
            ('مارينا', present: true),
          ],
        ]);
        expect(
          (loaded(cubit).presentCount, loaded(cubit).eligibleCount),
          (1, 2),
        );
        expect(
          loaded(cubit).sections.map((section) => section.presentCount),
          [1, 1],
        );
      },
    );

    group('with a servant of two study years present', () {
      late MeetingRosterEntry marina;

      setUp(() {
        marina = servant('مارينا', serves: [third, fourth]);
        f
          ..rosterPersons = [
            marina,
            servant('بيتر', serves: [fourth]),
          ]
          ..attendanceRecords = [recordOf(marina)]
          ..unmarkAttendanceRecord = recordOf(marina)
          ..markAttendanceRecord = recordOf(marina);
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
          await untilSomeoneIsPresent(cubit);

          await cubit.toggleAttendance(
            loaded(cubit).sections.first.entries.single,
          );
        },
        verify: (cubit) => expect(titlesAndAttendanceOf(cubit), nobodyPresent),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'undoing a removed mark brings it back under both study years',
        build: () => f.createCubit(),
        act: (cubit) async {
          await untilSomeoneIsPresent(cubit);
          await cubit.toggleAttendance(
            loaded(cubit).sections.first.entries.single,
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
            f.attendanceController.add([recordOf(marina)]);

            return recordOf(marina);
          });

          final marked = untilSomeoneIsPresent(cubit);
          f.presenter.undoLast();
          await marked;
        },
        verify: (cubit) => expect(titlesAndAttendanceOf(cubit), [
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
        setUp: () => when(
          () => f.dao.updateAttendanceTime(
            attendanceRecordId: any(named: 'attendanceRecordId'),
            datetime: any(named: 'datetime'),
          ),
        ).thenAnswer((_) async => recordOf(marina)),
        build: () => f.createCubit(),
        act: (cubit) async {
          await untilSomeoneIsPresent(cubit);

          await withClock(
            Clock.fixed(DateTime(2026, 7, 2, 12)),
            () => cubit.updateEntryAttendanceTime(
              loaded(cubit).sections.first.entries.single,
              const TimeOfDay(hour: 9, minute: 0),
            ),
          );
        },
        verify: (cubit) => expect(
          [
            for (final section in loaded(cubit).sections)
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
          await untilSomeoneIsPresent(cubit);
          cubit.togglePresenceFilter(AttendancePresenceFilter.present);
        },
        verify: (cubit) => expect(titlesAndAttendanceOf(cubit), [
          [third.name, ('مارينا', present: true)],
          [fourth.name, ('مارينا', present: true)],
        ]),
      );

      blocTest<RecordAttendanceCubit, RecordAttendanceState>(
        'showing only the absent leaves them out of both study years',
        build: () => f.createCubit(),
        act: (cubit) async {
          await untilSomeoneIsPresent(cubit);
          cubit.togglePresenceFilter(AttendancePresenceFilter.absent);
        },
        verify: (cubit) => expect(titlesAndAttendanceOf(cubit), [
          [fourth.name, ('بيتر', present: false)],
        ]),
      );
    });

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'lists a servant of two study years once in the search results',
      setUp: () => f.rosterPersons = [
        servant('مارينا', serves: [third, fourth]),
      ],
      build: () => f.fakeTime.run((_) => f.createCubit()),
      act: (cubit) {
        f.fakeTime.flushMicrotasks();
        f.typeSearchUntilSettled(cubit, ['مار']);
      },
      verify: (cubit) => expect(titlesAndAttendanceOf(cubit), [
        [third.name, ('مارينا', present: false)],
      ]),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'lists a servant of two study years once when nothing is grouped',
      setUp: () => f.rosterPersons = [
        servant('مارينا', serves: [third, fourth]),
      ],
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeGrouping(AttendanceGrouping.none);
      },
      verify: (cubit) => expect(
        loaded(cubit).entries.map((entry) => entry.person.name),
        ['مارينا'],
      ),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'keeps persons under their own study year, and those without one last',
      setUp: () => f
        ..meeting = RecordAttendanceFixture.makeMeeting()
        ..rosterPersons = [
          for (final (name, studyYear) in [
            ('أبانوب', null),
            ('بيتر', fourth),
            ('مينا', third),
          ])
            MeetingRosterEntry(
              asServant: false,
              person: Person(
                id: name,
                name: name,
                studyYear: studyYear,
              ),
              attendanceRecord: null,
              personAttendanceAnalysis: null,
            ),
        ],
      build: () => f.createCubit(),
      act: RecordAttendanceFixture.readyRoster,
      verify: (cubit) => expect(
        loaded(cubit).sections.map((section) => section.studyYear),
        [third, fourth, null],
      ),
    );
  });
}
