import 'package:church_admin/src/features/data_analysis/domain/models/attendance_counts.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_roster_member.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';

/// The servants of one served study year on a single day.
class StudyYearServantsAttendance {
  /// Null for the servants of the whole service, or of a group.
  final StudyYear? studyYear;

  /// Holds each servant once.
  final List<SingleDayRosterMember> servants;

  AttendanceCounts get counts => AttendanceCounts.ofDistinctPersons(servants);

  const StudyYearServantsAttendance({
    required this.studyYear,
    required this.servants,
  });

  AttendanceCounts countsOf(Gender gender) =>
      AttendanceCounts.ofDistinctPersons(
        servants.where((servant) => servant.gender == gender),
      );
}
