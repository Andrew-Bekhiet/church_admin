import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/meetings_listing_order.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meeting_attendance_summary.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_roster_member.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:graphql/client.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;
import 'package:uuid/uuid.dart' show UuidValue;

mixin AttendanceAnalysisQueries on DAOBase<Meeting> {
  static final DateTime _beforeAnyAttendance = DateTime(2000);

  Future<List<PersonMeetingAttendanceAnalysis>> getPersonAttendanceAnalysis({
    required String personId,
    required DateTimeRange range,
    required List<Meeting> meetings,
    bool? asServant,
  }) async {
    final meetingsById = {for (final meeting in meetings) meeting.id: meeting};

    final result = await _runAttendanceAnalysis(
      range: range,
      where: [
        Input_HistoryMeetingRosterBoolExp(
          personId: Input_UuidComparisonExp($_eq: personId.toUuid()),
        ),
        if (asServant != null)
          Input_HistoryMeetingRosterBoolExp(
            asServant: Input_BooleanComparisonExp($_eq: asServant),
          ),
      ],
      meetingIds: meetings.map((e) => e.id.toUuid()).toList(),
    );

    final heldDaysByMeetingId = {
      for (final meeting in result.historyMeetings)
        meeting.id.uuid: meeting.days.map((d) => d.day).nonNulls.toList(),
    };

    final rosterRowsByMeetingId = result.historyMeetingRoster.groupListsBy(
      (row) => row.meetingId?.uuid,
    );
    final meetingIdsReadableFirst = {
      ...heldDaysByMeetingId.keys,
      ...meetingsById.keys,
    };

    return [
      for (final meetingId in meetingIdsReadableFirst)
        if (meetingsById[meetingId] case final meeting?)
          for (final row
              in rosterRowsByMeetingId[meetingId] ??
                  const <Query_attendanceAnalysis_historyMeetingRoster>[])
            PersonMeetingAttendanceAnalysis.fromQueryResult(
              row,
              meeting,
              heldDaysByMeetingId[meetingId] ?? const [],
            ),
    ];
  }

  Future<MeetingsAttendanceAnalysis> getMeetingsAttendanceAnalysis({
    required MeetingsAnalysisSubject subject,
    required DateTimeRange range,
  }) async {
    final filters = _subjectFilters(subject);

    final result = await graphQLClient.queryAndReturnParsed(
      QueryOptions(
        document: documentNodeQuerymeetingsAttendanceAnalysis,
        operationName: 'meetingsAttendanceAnalysis',
        variables: Variables_Query_meetingsAttendanceAnalysis(
          dayFrom: range.start,
          dayTo: range.end,
          where: filters.where,
          demographicsWhere: filters.demographicsWhere,
          orderBy: MeetingsListingOrder.forMeetings,
        ).toJson(),
        parserFn: Query_meetingsAttendanceAnalysis.fromJson,
      ),
    );

    return MeetingsAttendanceAnalysis(
      title: subject.title,
      color: subject.color,
      meetings: result.historyMeetings
          .map(MeetingAttendanceSummary.fromQueryResult)
          .toList(),
    );
  }

  Future<MeetingsAttendanceAnalysis> getFullAttendanceAnalysis(
    Meeting meeting,
  ) => getMeetingsAttendanceAnalysis(
    subject: MeetingAnalysisSubject(meeting),
    range: DateTimeRange(start: _beforeAnyAttendance, end: clock.now()),
  );

  Future<List<SingleDayRosterMember>> getSingleDayRosterDemographics({
    required MeetingsAnalysisSubject subject,
    required DateTime day,
  }) async {
    final filters = _subjectFilters(subject);
    final result = await graphQLClient.queryAndReturnParsed(
      QueryOptions(
        document: documentNodeQuerymeetingsRosterDemographics,
        operationName: 'meetingsRosterDemographics',
        variables: Variables_Query_meetingsRosterDemographics(
          day: day,
          where: filters.where,
          rosterWhere: filters.rosterWhere,
        ).toJson(),
        parserFn: Query_meetingsRosterDemographics.fromJson,
      ),
    );

    return [
      for (final row in result.historyMeetingRoster)
        if (row.personId?.uuid case final personId?)
          SingleDayRosterMember(
            personId: personId,
            studyYearId: row.studyYearId,
            studyYearName: row.studyYearName,
            gender: Gender.fromIsMale(row.gender),
            attended: row.attendanceHistory.isNotEmpty,
          ),
    ];
  }

  Future<List<PersonMeetingAttendanceAnalysis>> getAttendanceAnalyses({
    required Meeting meeting,
    required DateTimeRange range,
    required bool asServant,
  }) async {
    final result = await _runAttendanceAnalysis(
      range: range,
      where: [
        Input_HistoryMeetingRosterBoolExp(
          asServant: Input_BooleanComparisonExp($_eq: asServant),
        ),
      ],
      meetingIds: [meeting.id.toUuid()],
    );

    final heldDays =
        result.historyMeetings.singleOrNull?.days
            .map((d) => d.day)
            .nonNulls
            .toList() ??
        [];

    return result.historyMeetingRoster
        .map(
          (row) => PersonMeetingAttendanceAnalysis.fromQueryResult(
            row,
            meeting,
            heldDays,
          ),
        )
        .toList();
  }

  Future<Query_attendanceAnalysis> _runAttendanceAnalysis({
    required DateTimeRange range,
    required List<Input_HistoryMeetingRosterBoolExp> where,
    required List<UuidValue> meetingIds,
  }) async {
    return graphQLClient.queryAndReturnParsed(
      QueryOptions(
        document: documentNodeQueryattendanceAnalysis,
        operationName: 'attendanceAnalysis',
        variables: Variables_Query_attendanceAnalysis(
          dayFrom: range.start,
          dayTo: range.end,
          meetingIds: meetingIds,
          where: where,
          meetingsOrderBy: MeetingsListingOrder.forMeetings,
        ).toJson(),
        parserFn: Query_attendanceAnalysis.fromJson,
      ),
    );
  }

  ({
    List<Input_HistoryMeetingsBoolExp> where,
    List<Input_HistoryMeetingDaysBoolExp> demographicsWhere,
    List<Input_HistoryMeetingRosterBoolExp> rosterWhere,
  })
  _subjectFilters(MeetingsAnalysisSubject subject) => switch (subject) {
    MeetingAnalysisSubject(:final meeting) => (
      where: [
        Input_HistoryMeetingsBoolExp(
          id: Input_UuidComparisonExp($_eq: meeting.id.toUuid()),
        ),
      ],
      demographicsWhere: const <Input_HistoryMeetingDaysBoolExp>[],
      rosterWhere: const <Input_HistoryMeetingRosterBoolExp>[],
    ),
    ServiceAnalysisSubject(:final service) => (
      where: [
        Input_HistoryMeetingsBoolExp(
          serviceId: Input_UuidComparisonExp($_eq: service.id.toUuid()),
        ),
      ],
      demographicsWhere: const <Input_HistoryMeetingDaysBoolExp>[],
      rosterWhere: const <Input_HistoryMeetingRosterBoolExp>[],
    ),
    GroupAnalysisSubject(:final group) => (
      where: [
        Input_HistoryMeetingsBoolExp(
          groupId: Input_UuidComparisonExp($_eq: group.id.toUuid()),
        ),
      ],
      demographicsWhere: const <Input_HistoryMeetingDaysBoolExp>[],
      rosterWhere: const <Input_HistoryMeetingRosterBoolExp>[],
    ),
    ClassAnalysisSubject(:final class$) => _classFilters(class$),
  };

  // Real meetings are almost always service-wide (no serviceStudyYear/
  // serviceGender set), so the class's study year/gender narrows the
  // attendee demographic rows rather than the meeting selection itself.
  ({
    List<Input_HistoryMeetingsBoolExp> where,
    List<Input_HistoryMeetingDaysBoolExp> demographicsWhere,
    List<Input_HistoryMeetingRosterBoolExp> rosterWhere,
  })
  _classFilters(Class class$) {
    final serviceId = class$.service?.id.toUuid() ?? class$.serviceId?.toUuid();
    final studyYearFrom = class$.studyYearFromOrder;
    final studyYearTo = class$.studyYearToOrder;
    final serviceIsMale = class$.serviceGender.isMale;

    return (
      where: [
        Input_HistoryMeetingsBoolExp(
          serviceId: switch (serviceId) {
            final serviceId? => Input_UuidComparisonExp($_eq: serviceId),
            null => null,
          },
        ),
      ],
      demographicsWhere: [
        Input_HistoryMeetingDaysBoolExp(
          studyYearId: switch ((studyYearFrom, studyYearTo)) {
            (final from?, final to?) => Input_SmallintComparisonExp(
              $_gte: from,
              $_lte: to,
            ),
            _ => null,
          },
          gender: switch (serviceIsMale) {
            final isMale? => Input_BooleanComparisonExp($_eq: isMale),
            null => null,
          },
        ),
      ],
      rosterWhere: [
        Input_HistoryMeetingRosterBoolExp(
          studyYearId: switch ((studyYearFrom, studyYearTo)) {
            (final from?, final to?) => Input_IntComparisonExp(
              $_gte: from,
              $_lte: to,
            ),
            _ => null,
          },
          gender: switch (serviceIsMale) {
            final isMale? => Input_BooleanComparisonExp($_eq: isMale),
            null => null,
          },
        ),
      ],
    );
  }
}
