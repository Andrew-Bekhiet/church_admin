import 'package:church_admin/src/core/graphql/scalars/color.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years/__generated__/fragments.gql.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_record.dart';
import 'package:church_admin/src/features/contacts/utils/phone_number_format.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'meeting_roster_entry.freezed.dart';

@freezed
class MeetingRosterEntry with _$MeetingRosterEntry {
  static StudyYear _studyYearOf(
    int order,
    Map<int, Fragment_StudyYear> studyYearsByOrder,
  ) => StudyYear(order: order, name: studyYearsByOrder[order]?.name ?? '');

  final bool asServant;

  final Person person;

  final AttendanceRecord? attendanceRecord;

  final List<String> phones;

  final List<StudyYear> servedStudyYears;

  final PersonMeetingAttendanceAnalysis? personAttendanceAnalysis;

  bool get servesWholeScope => asServant && servedStudyYears.isEmpty;
  bool get servesSeveralStudyYears => servedStudyYears.length > 1;

  bool get attended => attendanceRecord != null;
  AttendanceRecord? get attendance => attendanceRecord;
  DateTime? get attendanceTime => attendanceRecord?.datetime;

  const MeetingRosterEntry({
    required this.asServant,
    required this.person,
    required this.attendanceRecord,
    required this.personAttendanceAnalysis,
    this.phones = const [],
    this.servedStudyYears = const [],
  });

  factory MeetingRosterEntry.fromQueryResult(
    Query_historyMeetingRoster_historyMeetingRoster row, {
    required Map<int, Fragment_StudyYear> studyYearsByOrder,
  }) {
    final person = Person(
      id: row.personId?.uuid ?? '',
      name: row.name ?? '',
      gender: Gender.fromIsMale(row.gender),
      color: colorFromInt(row.color),
      studyYearId: row.studyYearId,
      photoUpdatedAt: row.photoUpdatedAt,
      blurhash: row.blurhash,
      studyYear: switch (row.studyYearId) {
        null => null,
        final studyYearId => _studyYearOf(studyYearId, studyYearsByOrder),
      },
    );

    return MeetingRosterEntry(
      asServant: row.asServant ?? false,
      person: person,
      personAttendanceAnalysis: null,
      attendanceRecord: null,
      phones: row.phones ?? const [],
      servedStudyYears: [
        for (final order in row.servedStudyYears ?? const <int>[])
          _studyYearOf(order, studyYearsByOrder),
      ],
    );
  }

  bool matchesSearch(String query) {
    if (query.isEmpty) return true;

    final personName = person.name.toLowerCase().trim();
    final phoneFragment = PhoneNumberFormat.normalizeForSearch(query);

    return personName.contains(query) ||
        phoneFragment.isNotEmpty &&
            phones.any((phone) => phone.contains(phoneFragment));
  }
}
