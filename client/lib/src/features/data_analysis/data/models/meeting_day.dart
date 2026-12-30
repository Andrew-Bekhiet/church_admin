import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'meeting_day.freezed.dart';

@freezed
class MeetingDay with _$MeetingDay {
  final DateTime day;

  final int personsCount;

  final int servantsCount;

  final int totalCount;

  const MeetingDay({
    required this.day,
    required this.personsCount,
    required this.servantsCount,
    required this.totalCount,
  });

  factory MeetingDay.fromQueryResult(
    Query_meetingsAttendanceAnalysis_historyMeetings_days data,
  ) => MeetingDay(
    day: data.day ?? DateTime.now(),
    personsCount: data.personsCount ?? 0,
    servantsCount: data.servantsCount ?? 0,
    totalCount: data.totalCount ?? 0,
  );

  MeetingDay operator +(MeetingDay other) => copyWith(
    personsCount: personsCount + other.personsCount,
    servantsCount: servantsCount + other.servantsCount,
    totalCount: totalCount + other.totalCount,
  );
}
