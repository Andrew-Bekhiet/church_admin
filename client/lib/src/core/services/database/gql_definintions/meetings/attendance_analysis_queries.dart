import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/meetings_analysis_filters.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/meetings_listing_order.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/study_years_by_order.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meeting_attendance_summary.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_roster_member.dart';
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
    final filters = MeetingsAnalysisFilters.of(subject);

    final result = await graphQLClient.queryAndReturnParsed(
      QueryOptions(
        document: documentNodeQuerymeetingsAttendanceAnalysis,
        operationName: 'meetingsAttendanceAnalysis',
        variables: Variables_Query_meetingsAttendanceAnalysis(
          dayFrom: range.start,
          dayTo: range.end,
          where: filters.meetingsWhere,
          daysWhere: filters.daysWhere,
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
    final filters = MeetingsAnalysisFilters.of(subject);
    final result = await graphQLClient.queryAndReturnParsed(
      QueryOptions(
        document: documentNodeQuerymeetingsRosterDemographics,
        operationName: 'meetingsRosterDemographics',
        variables: Variables_Query_meetingsRosterDemographics(
          day: day,
          where: filters.meetingsWhere,
          rosterWhere: filters.rosterWhere,
        ).toJson(),
        parserFn: Query_meetingsRosterDemographics.fromJson,
      ),
    );

    final studyYearsByOrder = result.studyYears.byOrder;

    return [
      for (final row in result.historyMeetingRoster)
        if (row.personId?.uuid case final personId?)
          SingleDayRosterMember.fromQueryResult(
            row,
            personId: personId,
            subject: subject,
            studyYearsByOrder: studyYearsByOrder,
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
}
