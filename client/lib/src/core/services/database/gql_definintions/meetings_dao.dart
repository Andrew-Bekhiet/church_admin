import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/dao_base.dart';
import 'package:church_admin/src/core/services/database/dao_bases/creatable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/streamable_dao.dart';
import 'package:church_admin/src/core/services/database/dao_bases/updatable_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/attendee_demographic_days.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/subscriptions.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/attendance_analysis_queries.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/attendee_demographic_day.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/meetings_listing_order.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/study_years_by_order.dart';
import 'package:church_admin/src/core/services/database/methods_templates/create_object_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_all_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_count_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/stream_single_by_id_config.dart';
import 'package:church_admin/src/core/services/database/methods_templates/update_object_config.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:graphql/client.dart';
import 'package:uuid/uuid.dart' show UuidValue;

class MeetingsDAO extends DAOBase<Meeting>
    with
        StreamableDAO<Meeting>,
        CreatableDAO<Meeting>,
        UpdatableDAO<Meeting>,
        AttendanceAnalysisQueries {
  static const int _listedMeetingsLimit = 500;

  @override
  late final StreamAllConfig<Meeting> baseStreamAllConfig =
      const StreamAllConfig(
        document: documentNodeSubscriptionwatchAllMeetings,
      );

  @override
  late final StreamSingleByIdConfig<Meeting> baseStreamSingleByIdConfig =
      StreamSingleByIdConfig(
        document: documentNodeSubscriptionwatchMeeting,
        varsConstructor: _streamSingleByIdVarsConstructor,
      );

  @override
  late final UpdateObjectConfig<Meeting> baseUpdateObjectConfig =
      UpdateObjectConfig(
        document: documentNodeMutationupdateMeeting,
        varsConstructor: _updateMeetingVarsConstructor,
      );

  @override
  late final CreateObjectConfig<Meeting> baseCreateObjectConfig =
      CreateObjectConfig(
        document: documentNodeMutationinsertMeeting,
        varsConstructor: _createMeetingVarsConstructor,
      );

  @override
  StreamCountConfig<Meeting>? get baseStreamCountConfig => null;

  MeetingsDAO({required super.db}) : super(fromJson: Meeting.fromJson);

  PaginatableStreamBase<Meeting> streamAllInListingOrder() =>
      streamAllWithConfig(
        streamAllConfig: baseStreamAllConfig.copyWith(
          transformRequest: (request) =>
              Variables_Subscription_watchAllMeetings(
                orderBy: MeetingsListingOrder.forMeetings,
                limit: request.pageSize + 1,
              ).toJson(),
        ),
        overrideTotalLimit: _listedMeetingsLimit,
      );

  Json _streamSingleByIdVarsConstructor({required UuidValue id}) =>
      Variables_Subscription_watchMeeting(id: id).toJson();

  Json _createMeetingVarsConstructor({required Meeting newObject}) =>
      Variables_Mutation_insertMeeting(
        object: newObject.toInsertInput(),
      ).toJson();

  Json _updateMeetingVarsConstructor({
    required Meeting newObject,
    required Meeting oldObject,
  }) => Variables_Mutation_updateMeeting(
    id: newObject.id.toUuid(),
    $set: newObject.toUpdateInput(oldMeeting: oldObject),
  ).toJson();

  Future<Meeting?> changeArchived({
    required String meetingId,
    required bool isArchived,
  }) {
    return graphQLClient.mutateAndReturnParsedNullable(
      MutationOptions(
        document: documentNodeMutationupdateMeeting,
        operationName: 'updateMeeting',
        variables: Variables_Mutation_updateMeeting(
          id: meetingId.toUuid(),
          $set: Input_HistoryMeetingsSetInput(isArchived: isArchived),
        ).toJson(),
        parserFn: (data) => db.parser.parseSingleOrNull(data, Meeting.fromJson),
      ),
    );
  }

  Future<List<MeetingRosterEntry>> getMeetingRoster({
    required String meetingId,
    required bool groupByStudyYear,
    int limit = 1000,
  }) async {
    final orderBy = [
      if (groupByStudyYear)
        Input_HistoryMeetingRosterOrderBy(studyYearId: Enum_OrderBy.ASC),
      Input_HistoryMeetingRosterOrderBy(name: Enum_OrderBy.ASC),
      Input_HistoryMeetingRosterOrderBy(personId: Enum_OrderBy.ASC),
    ];

    final result = await graphQLClient.queryAndReturnParsed(
      QueryOptions(
        document: documentNodeQueryhistoryMeetingRoster,
        operationName: 'historyMeetingRoster',
        variables: Variables_Query_historyMeetingRoster(
          meetingId: meetingId.toUuid(),
          orderBy: orderBy,
          limit: limit,
        ).toJson(),
        parserFn: Query_historyMeetingRoster.fromJson,
      ),
    );

    final studyYearsByOrder = result.studyYears.byOrder;

    return [
      for (final row in result.historyMeetingRoster)
        MeetingRosterEntry.fromQueryResult(
          row,
          studyYearsByOrder: studyYearsByOrder,
        ),
    ];
  }

  Stream<List<AttendanceRecord>> streamAttendanceHistory({
    required String meetingId,
    required DateTime fromDate,
    required DateTime toDate,
  }) {
    return graphQLClient.subscribeAndReturnParsed(
      SubscriptionOptions(
        document: documentNodeSubscriptionwatchAttendanceHistory,
        operationName: 'watchAttendanceHistory',
        variables: Variables_Subscription_watchAttendanceHistory(
          meetingId: meetingId.toUuid(),
          fromDate: fromDate,
          toDate: toDate,
        ).toJson(),
        parserFn: (data) =>
            db.parser.parseList(data, AttendanceRecord.fromJson),
      ),
    );
  }

  Future<AttendanceRecord> markAttendance({
    required String meetingId,
    required String personId,
    required DateTime datetime,
    bool asServant = false,
  }) {
    return graphQLClient.mutateAndReturnParsed(
      MutationOptions(
        document: documentNodeMutationmarkAttendance,
        operationName: 'markAttendance',
        variables: Variables_Mutation_markAttendance(
          object: Input_HistoryAttendanceHistoryInsertInput(
            meetingId: meetingId.toUuid(),
            personId: personId.toUuid(),
            asServant: asServant,
            datetime: datetime,
          ),
        ).toJson(),
        parserFn: (data) =>
            db.parser.parseSingle(data, AttendanceRecord.fromJson),
      ),
    );
  }

  Future<AttendanceRecord> unmarkAttendance({
    required String attendanceRecordId,
  }) {
    return graphQLClient.mutateAndReturnParsed(
      MutationOptions(
        document: documentNodeMutationunmarkAttendance,
        operationName: 'unmarkAttendance',
        variables: Variables_Mutation_unmarkAttendance(
          id: attendanceRecordId.toUuid(),
        ).toJson(),
        parserFn: (data) =>
            db.parser.parseSingle(data, AttendanceRecord.fromJson),
      ),
    );
  }

  Future<AttendanceRecord> updateAttendanceTime({
    required String attendanceRecordId,
    required DateTime datetime,
  }) {
    return graphQLClient.mutateAndReturnParsed(
      MutationOptions(
        document: documentNodeMutationupdateAttendanceTime,
        operationName: 'updateAttendanceTime',
        variables: Variables_Mutation_updateAttendanceTime(
          id: attendanceRecordId.toUuid(),
          datetime: datetime,
        ).toJson(),
        parserFn: (data) =>
            db.parser.parseSingle(data, AttendanceRecord.fromJson),
      ),
    );
  }

  Future<List<Meeting>> getPersonMeetings({
    required String personId,
    bool? asServant,
  }) async {
    final where = [
      if (asServant != null)
        Input_HistoryMeetingRosterBoolExp(
          asServant: Input_BooleanComparisonExp($_eq: asServant),
        ),
    ];

    final result = await graphQLClient.queryAndReturnParsed(
      QueryOptions(
        document: documentNodeQuerypersonMeetings,
        operationName: 'personMeetings',
        variables: Variables_Query_personMeetings(
          personId: personId.toUuid(),
          where: where,
          orderBy: MeetingsListingOrder.forRoster,
        ).toJson(),
        parserFn: Query_personMeetings.fromJson,
      ),
    );

    final meetings = [
      for (final row in result.historyMeetingRoster)
        if (row.meeting case final meeting?) Meeting.fromJson(meeting.toJson()),
    ];

    return {
      for (final meeting in meetings) meeting.id: meeting,
    }.values.toList();
  }

  PaginatableStreamBase<LastRecordedByInfo> paginatePersonAttendance({
    required String personId,
    required String meetingId,
    bool asServant = false,
    int? limit,
  }) {
    return PaginatableStream.simple(
      pageSize: limit ?? PaginatableStream.defaultPageSize,
      factory: (request) {
        return graphQLClient.subscribeAndReturnParsed(
          SubscriptionOptions(
            document: documentNodeSubscriptionpersonMeetingAttendance,
            operationName: 'personMeetingAttendance',
            variables: Variables_Subscription_personMeetingAttendance(
              where: [
                Input_HistoryAttendanceHistoryBoolExp(
                  personId: Input_UuidComparisonExp($_eq: personId.toUuid()),
                  meetingId: Input_UuidComparisonExp($_eq: meetingId.toUuid()),
                  asServant: Input_BooleanComparisonExp($_eq: asServant),
                ),
                if (request.cursor case final cursor?)
                  Input_HistoryAttendanceHistoryBoolExp(
                    datetime: Input_TimestamptzComparisonExp(
                      $_lt: cursor.time,
                    ),
                  ),
              ],
              orderBy: [
                Input_HistoryAttendanceHistoryOrderBy(
                  datetime: Enum_OrderBy.DESC,
                ),
              ],
              limit: request.pageSize,
            ).toJson(),
            parserFn: (data) => db.parser.parsePage(
              data,
              LastRecordedByInfo.fromJson,
              pageSize: request.pageSize,
            ),
          ),
        );
      },
    );
  }

  Future<List<AttendeeDemographicDay>> getAttendeeDemographicDays(
    Meeting meeting,
  ) async {
    final result = await graphQLClient.queryAndReturnParsed(
      QueryOptions(
        document: documentNodeQueryattendeeDemographicDays,
        operationName: 'attendeeDemographicDays',
        variables: Variables_Query_attendeeDemographicDays(
          meetingId: meeting.id.toUuid(),
        ).toJson(),
        parserFn: Query_attendeeDemographicDays.fromJson,
      ),
    );

    return [
      for (final row in result.historyMeetingDays)
        if (row.day case final day?)
          AttendeeDemographicDay.fromQueryResult(day, row),
    ];
  }
}
