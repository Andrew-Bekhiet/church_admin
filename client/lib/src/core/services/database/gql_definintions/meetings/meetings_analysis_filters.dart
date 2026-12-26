import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';

class MeetingsAnalysisFilters {
  static Input_BooleanComparisonExp? _genderExp(Class class$) =>
      switch (class$.serviceGender.isMale) {
        final isMale? => Input_BooleanComparisonExp($_eq: isMale),
        null => null,
      };

  // Hasura has no "overlaps" operator for arrays.
  static List<Input_IntArrayComparisonExp> _servesAnyStudyYearExps(
    Class class$,
  ) => [
    for (final order in _studyYearOrdersOf(class$))
      Input_IntArrayComparisonExp($_contains: [order]),
  ];

  static List<int> _studyYearOrdersOf(Class class$) => switch (class$) {
    Class(:final studyYearFromOrder?, :final studyYearToOrder?) => [
      for (int order = studyYearFromOrder; order <= studyYearToOrder; order++)
        order,
    ],
    _ => const [],
  };

  final List<Input_HistoryMeetingsBoolExp> where;
  final List<Input_HistoryMeetingDaysBoolExp> demographicsWhere;
  final List<Input_HistoryMeetingRosterBoolExp> rosterWhere;

  final Class? _class;

  const MeetingsAnalysisFilters._ofMeetings(this.where)
    : demographicsWhere = const [],
      rosterWhere = const [],
      _class = null;

  // Real meetings are almost always service-wide (no serviceStudyYear/
  // serviceGender set), so the class's study year/gender narrows the
  // attendee demographic rows rather than the meeting selection itself.
  // A servants-only meeting is not held for the class, and would lower its
  // average.
  MeetingsAnalysisFilters._ofClass(Class class$)
    : _class = class$,
      where = [
        Input_HistoryMeetingsBoolExp(
          serviceId: switch (class$.service?.id ?? class$.serviceId) {
            final serviceId? => Input_UuidComparisonExp(
              $_eq: serviceId.toUuid(),
            ),
            null => null,
          },
          audience: Input_MeetingAudienceComparisonExp(
            $_neq: MeetingAudience.onlyServants.name,
          ),
        ),
      ],
      demographicsWhere = [
        Input_HistoryMeetingDaysBoolExp(
          $_or: [
            Input_HistoryMeetingDaysBoolExp(
              servedStudyYears: Input_IntArrayComparisonExp($_isNull: true),
              studyYearId: switch (class$) {
                Class(:final studyYearFromOrder?, :final studyYearToOrder?) =>
                  Input_SmallintComparisonExp(
                    $_gte: studyYearFromOrder,
                    $_lte: studyYearToOrder,
                  ),
                _ => null,
              },
              gender: _genderExp(class$),
            ),
            for (final servesStudyYear in _servesAnyStudyYearExps(class$))
              switch (class$.serviceGender) {
                Gender.any => Input_HistoryMeetingDaysBoolExp(
                  servedStudyYears: servesStudyYear,
                ),
                Gender.male => Input_HistoryMeetingDaysBoolExp(
                  studyYearsOfServedMales: servesStudyYear,
                ),
                Gender.female => Input_HistoryMeetingDaysBoolExp(
                  studyYearsOfServedFemales: servesStudyYear,
                ),
              },
          ],
        ),
      ],
      rosterWhere = [
        Input_HistoryMeetingRosterBoolExp(
          $_or: [
            Input_HistoryMeetingRosterBoolExp(
              asServant: Input_BooleanComparisonExp($_eq: false),
              studyYearId: switch (class$) {
                Class(:final studyYearFromOrder?, :final studyYearToOrder?) =>
                  Input_IntComparisonExp(
                    $_gte: studyYearFromOrder,
                    $_lte: studyYearToOrder,
                  ),
                _ => null,
              },
              gender: _genderExp(class$),
            ),
            for (final servesStudyYear in _servesAnyStudyYearExps(class$))
              switch (class$.serviceGender) {
                Gender.any => Input_HistoryMeetingRosterBoolExp(
                  servedStudyYears: servesStudyYear,
                ),
                Gender.male => Input_HistoryMeetingRosterBoolExp(
                  studyYearsOfServedMales: servesStudyYear,
                ),
                Gender.female => Input_HistoryMeetingRosterBoolExp(
                  studyYearsOfServedFemales: servesStudyYear,
                ),
              },
          ],
        ),
      ];

  factory MeetingsAnalysisFilters.of(MeetingsAnalysisSubject subject) =>
      switch (subject) {
        MeetingAnalysisSubject(:final meeting) =>
          MeetingsAnalysisFilters._ofMeetings([
            Input_HistoryMeetingsBoolExp(
              id: Input_UuidComparisonExp($_eq: meeting.id.toUuid()),
            ),
          ]),
        ServiceAnalysisSubject(:final service) =>
          MeetingsAnalysisFilters._ofMeetings([
            Input_HistoryMeetingsBoolExp(
              serviceId: Input_UuidComparisonExp($_eq: service.id.toUuid()),
            ),
          ]),
        GroupAnalysisSubject(:final group) =>
          MeetingsAnalysisFilters._ofMeetings([
            Input_HistoryMeetingsBoolExp(
              groupId: Input_UuidComparisonExp($_eq: group.id.toUuid()),
            ),
          ]),
        ClassAnalysisSubject(:final class$) => MeetingsAnalysisFilters._ofClass(
          class$,
        ),
      };

  /// Leaves out the study years the servant serves outside the class.
  List<int> servedStudyYearOrdersOf(
    Query_meetingsRosterDemographics_historyMeetingRoster row,
  ) {
    final class$ = _class;
    if (class$ == null) return row.servedStudyYears ?? const [];

    final servedForClassGender = switch (class$.serviceGender) {
      Gender.any => row.servedStudyYears,
      Gender.male => row.studyYearsOfServedMales,
      Gender.female => row.studyYearsOfServedFemales,
    };

    return _studyYearOrdersOf(
      class$,
    ).where((servedForClassGender ?? const []).contains).toList();
  }
}
