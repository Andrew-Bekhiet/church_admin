import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/attendee_demographic_days.gql.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// At least one person of this study year and gender attended on this day.
@immutable
class AttendeeDemographicDay with Equatable {
  final DateTime day;
  final StudyYear? studyYear;
  final Gender gender;

  @override
  List<Object?> get props => [day, studyYear, gender];

  const AttendeeDemographicDay({
    required this.day,
    required this.gender,
    this.studyYear,
  });

  factory AttendeeDemographicDay.fromQueryResult(
    DateTime day,
    Query_attendeeDemographicDays_historyMeetingDays row,
  ) => AttendeeDemographicDay(
    day: day,
    studyYear: switch (row.studyYear) {
      final studyYear? => StudyYear(
        order: studyYear.order,
        name: studyYear.name,
      ),
      null => null,
    },
    gender: Gender.fromIsMale(row.gender),
  );
}
