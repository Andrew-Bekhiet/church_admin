import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years/__generated__/fragments.gql.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';

/// A distinct roster person for a single day, as returned by the
/// `meetingsRosterDemographics` query. Carries the class slice (study year +
/// gender) the person belongs to and whether they attended that day.
///
/// A person may appear in several rows (one per meeting and per servant/member
/// role); the analysis collapses them by [personId].
class SingleDayRosterMember {
  final String personId;
  final int? studyYearId;
  final String? studyYearName;
  final Gender gender;
  final bool attended;
  final bool asServant;

  final List<StudyYear> servedStudyYears;

  bool get servesWholeScope => asServant && servedStudyYears.isEmpty;

  const SingleDayRosterMember({
    required this.personId,
    required this.attended,
    this.gender = Gender.any,
    this.asServant = false,
    this.servedStudyYears = const [],
    this.studyYearId,
    this.studyYearName,
  });

  factory SingleDayRosterMember.fromQueryResult(
    Query_meetingsRosterDemographics_historyMeetingRoster row, {
    required String personId,
    required MeetingsAnalysisSubject subject,
    required Map<int, Fragment_StudyYear> studyYearsByOrder,
  }) {
    final servedOrders = switch (subject) {
      ClassAnalysisSubject(:final class$) => class$.studyYearOrders.where(
        (switch (class$.serviceGender) {
                  Gender.any => row.servedStudyYears,
                  Gender.male => row.studyYearsOfServedMales,
                  Gender.female => row.studyYearsOfServedFemales,
                } ??
                const <int>[])
            .contains,
      ),
      _ => row.servedStudyYears ?? const <int>[],
    };

    return SingleDayRosterMember(
      personId: personId,
      studyYearId: row.studyYearId,
      studyYearName: row.studyYearName,
      gender: Gender.fromIsMale(row.gender),
      attended: row.attendanceHistory.isNotEmpty,
      asServant: row.asServant ?? false,
      servedStudyYears: [
        for (final order in servedOrders)
          StudyYear(order: order, name: studyYearsByOrder[order]?.name ?? ''),
      ],
    );
  }
}
