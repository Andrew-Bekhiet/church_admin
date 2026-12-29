import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';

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
    for (final order in class$.studyYearOrders)
      Input_IntArrayComparisonExp($_contains: [order]),
  ];

  final List<Input_HistoryMeetingsBoolExp> meetingsWhere;
  final List<Input_HistoryMeetingDaysBoolExp> daysWhere;
  final List<Input_HistoryMeetingRosterBoolExp> rosterWhere;

  const MeetingsAnalysisFilters._ofMeetings(this.meetingsWhere)
    : daysWhere = const [],
      rosterWhere = const [];

  // Real meetings are almost always service-wide (no serviceStudyYear/
  // serviceGender set), so the class's study year/gender narrows the
  // attendee demographic rows rather than the meeting selection itself.
  // A servants-only meeting is not held for the class, and would lower its
  // average.
  MeetingsAnalysisFilters._ofClass(Class class$)
    : meetingsWhere = [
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
      daysWhere = [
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
}
