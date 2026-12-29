import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/attendance/presentation/utils/attendance_roster_section_title.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:rxdart/rxdart.dart';

import 'record_attendance_fixture.dart';

abstract final class RosterSectionsFixtures {
  static MeetingRosterEntry makeServantEntry(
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

  static AttendanceRecord makeAttendanceRecordOf(MeetingRosterEntry servant) =>
      AttendanceRecord(
        id: 'record of ${servant.person.id}',
        meetingId: RecordAttendanceFixture.meetingId,
        personId: servant.person.id,
        datetime: DateTime(2026, 7, 2, 10),
        asServant: true,
      );

  static RecordAttendanceLoaded loadedStateOf(RecordAttendanceCubit cubit) =>
      cubit.state as RecordAttendanceLoaded;

  static List<List<Object>> summarizeSectionAttendance(
    RecordAttendanceCubit cubit,
  ) => [
    for (final section in loadedStateOf(cubit).sections)
      [
        section.titleIn(
          t,
          wholeScope: loadedStateOf(cubit).meeting.wholeScope,
        ),
        for (final entry in section.entries)
          (entry.person.name, present: entry.attended),
      ],
  ];

  static Future<void> waitUntilSomeoneIsPresent(RecordAttendanceCubit cubit) =>
      cubit.stream.whereType<RecordAttendanceLoaded>().firstWhere(
        (state) => state.entries.any((entry) => entry.attended),
      );
}
