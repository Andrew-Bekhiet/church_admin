import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';

typedef AttendanceRosterSectionKey = ({bool ofServants, int? studyYear});

/// The part of a roster listed under one study year, or under none. A servant
/// is in the section of every study year they serve.
class AttendanceRosterSection {
  static List<AttendanceRosterSection> sectionsOf(
    List<MeetingRosterEntry> entries, {
    required WholeScopeServants wholeScopeServants,
    required bool listsServantsOnce,
  }) {
    final entriesByRole = entries.groupListsBy((entry) => entry.asServant);

    return [
      ..._sectionsOfPersons(entriesByRole[false] ?? const []),
      ..._sectionsOfServants(
        entriesByRole[true] ?? const [],
        wholeScopeServants: wholeScopeServants,
        listsServantsOnce: listsServantsOnce,
      ),
    ];
  }

  static List<AttendanceRosterSection> _sectionsOfPersons(
    List<MeetingRosterEntry> persons,
  ) => [
    for (final MapEntry(key: studyYear, value: entries)
        in persons.groupListsBy((entry) => entry.person.studyYear).entries)
      AttendanceRosterSection(
        ofServants: false,
        studyYear: studyYear,
        title: studyYear?.name ?? 'بدون سنة دراسية',
        entries: entries,
      ),
  ];

  static List<AttendanceRosterSection> _sectionsOfServants(
    List<MeetingRosterEntry> servants, {
    required WholeScopeServants wholeScopeServants,
    required bool listsServantsOnce,
  }) {
    final servantsOfWholeScope = <MeetingRosterEntry>[];
    final servantsByStudyYear = <StudyYear, List<MeetingRosterEntry>>{};

    for (final servant in servants) {
      if (servant.servedStudyYears.isEmpty) {
        servantsOfWholeScope.add(servant);
        continue;
      }

      for (final studyYear in servant.servedStudyYears.take(
        listsServantsOnce ? 1 : servant.servedStudyYears.length,
      )) {
        servantsByStudyYear.putIfAbsent(studyYear, () => []).add(servant);
      }
    }

    return [
      if (servantsOfWholeScope.isNotEmpty)
        AttendanceRosterSection(
          ofServants: true,
          studyYear: null,
          title: wholeScopeServants.label,
          entries: servantsOfWholeScope,
        ),
      for (final MapEntry(key: studyYear, value: entries)
          in servantsByStudyYear.entries.sortedBy((e) => e.key.order))
        AttendanceRosterSection(
          ofServants: true,
          studyYear: studyYear,
          title: studyYear.name,
          entries: entries,
        ),
    ];
  }

  final bool ofServants;
  final StudyYear? studyYear;
  final String title;
  final List<MeetingRosterEntry> entries;

  AttendanceRosterSectionKey get key => (
    ofServants: ofServants,
    studyYear: studyYear?.order,
  );

  int get presentCount => entries.where((entry) => entry.attended).length;

  const AttendanceRosterSection({
    required this.ofServants,
    required this.studyYear,
    required this.title,
    required this.entries,
  });
}
