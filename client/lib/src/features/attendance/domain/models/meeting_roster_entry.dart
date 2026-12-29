import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings/__generated__/queries.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/metadata/study_years/__generated__/fragments.gql.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';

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

  String? severalServedStudyYearsLabel({required StudyYear? listedUnder}) {
    if (!servesSeveralStudyYears) return null;

    final others = servedStudyYears.whereNot((year) => year == listedUnder);
    if (others.length == 1) return 'أيضًا في ${others.single.name}';

    return Intl.plural(
      servedStudyYears.length,
      few: 'يخدم ${servedStudyYears.length} سنوات',
      other: 'يخدم ${servedStudyYears.length} سنة',
      locale: 'ar',
    );
  }
}
