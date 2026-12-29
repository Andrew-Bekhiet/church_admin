import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';

abstract final class MeetingsListingOrder {
  static final List<Input_HistoryMeetingsOrderBy> forMeetings = [
    Input_HistoryMeetingsOrderBy(
      group: Input_GroupsOrderBy(name: Enum_OrderBy.ASC_NULLS_FIRST),
    ),
    Input_HistoryMeetingsOrderBy(groupId: Enum_OrderBy.ASC_NULLS_FIRST),
    Input_HistoryMeetingsOrderBy(
      service: Input_ServicesOrderBy(
        studyYearFromId: Enum_OrderBy.ASC_NULLS_LAST,
      ),
    ),
    Input_HistoryMeetingsOrderBy(
      service: Input_ServicesOrderBy(
        studyYearToId: Enum_OrderBy.ASC_NULLS_LAST,
      ),
    ),
    Input_HistoryMeetingsOrderBy(
      service: Input_ServicesOrderBy(name: Enum_OrderBy.ASC_NULLS_LAST),
    ),
    Input_HistoryMeetingsOrderBy(
      serviceStudyYear: Enum_OrderBy.ASC_NULLS_FIRST,
    ),
    Input_HistoryMeetingsOrderBy(serviceGender: Enum_OrderBy.DESC_NULLS_FIRST),
    Input_HistoryMeetingsOrderBy(name: Enum_OrderBy.ASC),
    Input_HistoryMeetingsOrderBy(id: Enum_OrderBy.ASC),
  ];

  static final List<Input_HistoryMeetingRosterOrderBy> forRoster = [
    for (final meetingOrder in forMeetings)
      Input_HistoryMeetingRosterOrderBy(meeting: meetingOrder),
  ];
}
