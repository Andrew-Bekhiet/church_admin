import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;

/// What a meeting has to export for this servant, whatever he chooses.
class ExportableAttendance {
  final Meeting meeting;
  final Set<DateTime> heldDays;

  /// Includes whoever attended and has since left the roster.
  final List<AttendingPersons> attendingPersons;

  /// Null for an archived meeting, which has no roster.
  final List<MeetingRosterEntry>? roster;
  final AttendanceExportRights rights;

  late final List<Person>? _rosterPersons = roster
      ?.where((entry) => !entry.asServant)
      .map((entry) => entry.person)
      .where(
        (person) => rights.includesPersonsOf(
          studyYearOrder: person.studyYear?.order,
          gender: person.gender,
        ),
      )
      .toList();

  late final List<AttendingPersons> _exportableAttendingPersons =
      attendingPersons
          .where(
            (persons) => rights.includesPersonsOf(
              studyYearOrder: persons.studyYear?.order,
              gender: persons.gender,
            ),
          )
          .toList();

  /// The years of the persons this servant may export, now or on a held day.
  late final List<StudyYear> studyYears = EqualitySet.from(
    EqualityBy<StudyYear, int>((studyYear) => studyYear.order),
    [
      ...?_rosterPersons?.map((person) => person.studyYear),
      ..._exportableAttendingPersons.map((persons) => persons.studyYear),
    ].nonNulls,
  ).sortedBy((studyYear) => studyYear.order);

  ExportableAttendance({
    required this.meeting,
    required this.heldDays,
    required this.attendingPersons,
    required this.roster,
    required this.rights,
  });

  AttendanceExportForecast forecastFor(AttendanceExportOptions options) {
    final heldDaysCount = heldDays.where(options.includesDay).length;
    if (heldDaysCount == 0) return const AttendanceExportWithoutDays();

    final MeetingAudience(:includesPersons, :includesServants) =
        options.audience;
    final rosterPersonsCount = includesPersons
        ? _countRosterPersonsIn(options)
        : null;
    final hasAttendingPersons =
        includesPersons && _hasAttendingPersonsIn(options);
    if (!includesServants &&
        !hasAttendingPersons &&
        (rosterPersonsCount ?? 0) == 0) {
      return AttendanceExportWithoutPeople(isFiltered: options.isFiltered);
    }

    // The roster does not tell which study years a servant administers, but a
    // group's servants serve all of it.
    final canCountServants = !options.isFiltered || meeting.groupId != null;

    return AttendanceExportCounted(
      heldDaysCount: heldDaysCount,
      rosterPersonsCount: rosterPersonsCount,
      rosterServantsCount: includesServants && canCountServants
          ? roster?.where((entry) => entry.asServant).length
          : null,
      hasUncountedServants:
          roster != null && includesServants && !canCountServants,
      hasOnlyFormerPersons: rosterPersonsCount == 0 && hasAttendingPersons,
    );
  }

  int? _countRosterPersonsIn(AttendanceExportOptions options) => _rosterPersons
      ?.where(
        (person) => options.includesPersonsOf(
          studyYearOrder: person.studyYear?.order,
          gender: person.gender,
        ),
      )
      .length;

  bool _hasAttendingPersonsIn(AttendanceExportOptions options) =>
      _exportableAttendingPersons.any(
        (persons) =>
            options.includesDay(DateUtils.dateOnly(persons.day)) &&
            options.includesPersonsOf(
              studyYearOrder: persons.studyYear?.order,
              gender: persons.gender,
            ),
      );
}
