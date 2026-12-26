import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';

class MeetingEditRights {
  final bool _recordsAllPersons;
  final bool _recordsAllServants;
  final List<RecordAttendanceScope> _scopes;

  bool get _recordsChurchWide => _recordsAllPersons || _recordsAllServants;

  MeetingEditRights.of(User? user)
    : _recordsAllPersons =
          _readsAllData(user) &&
          (user?.permissions.recordAllAttendance ?? false),
      _recordsAllServants =
          _readsAllData(user) &&
          (user?.permissions.recordAllServantsAttendance ?? false),
      _scopes = [
        for (final adminOn in user?.adminOn ?? const <AdminOnData>[])
          if (RecordAttendanceScope.fromAdminOnData(adminOn) case final scope?
              when scope.canRecordPersons || scope.canRecordServants)
            scope,
      ];

  static bool _readsAllData(User? user) =>
      user?.permissions.readAllData ?? false;

  bool mayRecordPersonsOf(Meeting meeting) =>
      _recordsAllPersons ||
      _scopes.any(
        (scope) => scope.canRecordPersons && scope.coversEveryoneIn(meeting),
      );

  bool mayRecordServantsOf(Meeting meeting) =>
      _recordsAllServants ||
      _scopes.any(
        (scope) => scope.canRecordServants && scope.coversEveryoneIn(meeting),
      );

  bool mayEdit(Meeting meeting) =>
      meeting.audience.includesPersons && mayRecordPersonsOf(meeting) ||
      meeting.audience.includesServants && mayRecordServantsOf(meeting);

  bool maySave(Meeting edited, {required Meeting? saved}) =>
      mayEdit(edited) &&
      _recordingsFromPunchesIn(edited)
          .difference(_recordingsFromPunchesIn(saved))
          .every(
            (newRecording) => newRecording.ofServants
                ? mayRecordServantsOf(edited)
                : mayRecordPersonsOf(edited),
          );

  bool mayCreateSomeMeetingBeside(Meeting blank) =>
      _recordsChurchWide || _scopes.any((scope) => scope.coversMeeting(blank));

  List<StudyYear>? onlyStudyYearsToCreateIn(Service service) {
    final studyYears = [
      for (final scope in _scopes)
        if (scope is ServiceAttendanceScope && scope.service.id == service.id)
          scope.studyYear,
    ];

    return _recordsChurchWide || studyYears.contains(null)
        ? null
        : studyYears.nonNulls.toSet().sorted(
            (a, b) => a.order.compareTo(b.order),
          );
  }

  Set<PunchRecording> _recordingsFromPunchesIn(Meeting? meeting) =>
      meeting?.autoAttendanceSchedule?.recordingsAmong(meeting.audience) ??
      const {};
}
