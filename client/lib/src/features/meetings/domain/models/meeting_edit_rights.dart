import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';

class MeetingEditRights {
  final bool _recordsAllPersons;
  final bool _recordsAllServants;
  final List<RecordAttendanceScope> _scopes;

  bool get _recordsChurchWide => _recordsAllPersons || _recordsAllServants;

  MeetingEditRights.of(User? user)
    : _recordsAllPersons = user?.permissions.canRecordAllPersons ?? false,
      _recordsAllServants = user?.permissions.canRecordAllServants ?? false,
      _scopes = [
        for (final adminOn in user?.adminOn ?? const <AdminOnData>[])
          if (RecordAttendanceScope.fromAdminOnData(adminOn) case final scope?
              when scope.canRecordPersons || scope.canRecordServants)
            scope,
      ];

  bool mayRecordAllPersonsOf(Meeting meeting) =>
      _recordsAllPersons ||
      _scopes.any(
        (scope) => scope.canRecordPersons && scope.coversEveryoneIn(meeting),
      );

  bool mayRecordAllServantsOf(Meeting meeting) =>
      _recordsAllServants ||
      _scopes.any(
        (scope) => scope.canRecordServants && scope.coversEveryoneIn(meeting),
      );

  bool mayEdit(Meeting meeting) =>
      meeting.audience.includesPersons && mayRecordAllPersonsOf(meeting) ||
      meeting.audience.includesServants && mayRecordAllServantsOf(meeting);

  bool maySave(Meeting edited, {required Meeting? saved}) =>
      mayEdit(edited) &&
      _mayAddOrTakeOutWhoeverDiffersIn(edited, saved: saved) &&
      _mayRecordAllOf(
        _buildPunchRecordingsForMeeting(
          edited,
        ).difference(_buildPunchRecordingsForMeeting(saved)),
        edited,
      ) &&
      mayStopPunchRecordingsMissingFrom(edited, saved: saved);

  bool mayStopPunchRecordingsMissingFrom(
    Meeting edited, {
    required Meeting? saved,
  }) => _mayRecordAllOf(
    _buildPunchRecordingsForMeeting(
      saved,
    ).difference(_buildPunchRecordingsForMeeting(edited)),
    edited,
  );

  bool mayCreateSomeMeetingFor(CreateMeeting intent) =>
      _recordsChurchWide ||
      _scopes.any((scope) => scope.coversMeeting(intent.blankMeeting));

  List<StudyYear>? resolveStudyYearCreationRestriction(Service service) {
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

  bool _mayRecordAllOf(Set<PunchRecording> recordings, Meeting meeting) =>
      recordings.every(
        (recording) => recording.ofServants
            ? mayRecordAllServantsOf(meeting)
            : mayRecordAllPersonsOf(meeting),
      );

  bool _mayAddOrTakeOutWhoeverDiffersIn(
    Meeting edited, {
    required Meeting? saved,
  }) {
    if (saved == null) return true;

    final addsOrTakesOutPersons =
        saved.audience.includesPersons != edited.audience.includesPersons;
    final addsOrTakesOutServants =
        saved.audience.includesServants != edited.audience.includesServants;

    return (!addsOrTakesOutPersons || mayRecordAllPersonsOf(edited)) &&
        (!addsOrTakesOutServants || mayRecordAllServantsOf(edited));
  }

  Set<PunchRecording> _buildPunchRecordingsForMeeting(Meeting? meeting) =>
      meeting?.autoAttendanceSchedule?.buildPunchRecordingsForAudience(
        meeting.audience,
      ) ??
      const {};
}
