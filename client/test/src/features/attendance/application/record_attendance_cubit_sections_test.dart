import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/attendance/application/attendance_grouping.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;
import 'package:mocktail/mocktail.dart';

import '../../../utils.dart';
import '../support/record_attendance_fixture.dart';
import '../support/roster_sections_fixtures.dart';

void main() {
  group('the grouped roster', () {
    final university = StudyYear(order: 14, name: 'ثانية جامعة');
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
      'lists the servants of the whole service first, then a servant under '
      'every study year they serve',
      setUp: () => f.rosterPersons = [
        RosterSectionsFixtures.makeServantEntry(
          'مارينا',
          serves: [third, fourth],
          ownStudyYear: university,
        ),
        RosterSectionsFixtures.makeServantEntry('بيتر', serves: [fourth]),
        RosterSectionsFixtures.makeServantEntry(
          'أبانوب',
          serves: const [],
          ownStudyYear: third,
        ),
      ],
      build: () => f.createCubit(),
      act: RecordAttendanceFixture.readyRoster,
      verify: (cubit) =>
          expect(RosterSectionsFixtures.summarizeSectionAttendance(cubit), [
            [
              'خدام كل السنوات',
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
        RosterSectionsFixtures.makeServantEntry(
          'ب',
          serves: const [],
          ownStudyYear: third,
        ),
        RosterSectionsFixtures.makeServantEntry(
          'أ',
          serves: const [],
          ownStudyYear: university,
        ),
      ],
      build: () => f.createCubit(),
      act: RecordAttendanceFixture.readyRoster,
      verify: (cubit) =>
          expect(RosterSectionsFixtures.summarizeSectionAttendance(cubit), [
            [
              'خدام كل السنوات',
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
        ..rosterPersons = [
          RosterSectionsFixtures.makeServantEntry('أبانوب', serves: const []),
        ],
      build: () => f.createCubit(),
      act: RecordAttendanceFixture.readyRoster,
      verify: (cubit) =>
          expect(RosterSectionsFixtures.summarizeSectionAttendance(cubit), [
            ['خدام المجموعة', ('أبانوب', present: false)],
          ]),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'lists a servant of two study years once in the search results',
      setUp: () => f.rosterPersons = [
        RosterSectionsFixtures.makeServantEntry(
          'مارينا',
          serves: [third, fourth],
        ),
      ],
      build: () => f.fakeTime.run((_) => f.createCubit()),
      act: (cubit) {
        f.fakeTime.flushMicrotasks();
        f.typeSearchUntilSettled(cubit, ['مار']);
      },
      verify: (cubit) =>
          expect(RosterSectionsFixtures.summarizeSectionAttendance(cubit), [
            [third.name, ('مارينا', present: false)],
          ]),
    );

    blocTest<RecordAttendanceCubit, RecordAttendanceState>(
      'lists a servant of two study years once when nothing is grouped',
      setUp: () => f.rosterPersons = [
        RosterSectionsFixtures.makeServantEntry(
          'مارينا',
          serves: [third, fourth],
        ),
      ],
      build: () => f.createCubit(),
      act: (cubit) async {
        await RecordAttendanceFixture.readyRoster(cubit);
        cubit.changeGrouping(AttendanceGrouping.none);
      },
      verify: (cubit) => expect(
        RosterSectionsFixtures.loadedStateOf(cubit).entries
            .map((entry) => entry.person.name),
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
        RosterSectionsFixtures.loadedStateOf(cubit).sections
            .map((section) => section.studyYear),
        [third, fourth, null],
      ),
    );
  });
}
