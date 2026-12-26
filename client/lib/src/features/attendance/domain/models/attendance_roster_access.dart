import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance/domain/attendance_record_rights.dart';
import 'package:equatable/equatable.dart';

final class AttendanceRosterAccess with Equatable {
  static const int _lastDayAgeOpenForRecording = 7;

  static bool _isOldDay(DateTime day) =>
      CairoDay.today().daysSince(
        CairoDay(year: day.year, month: day.month, day: day.day),
      ) >
      _lastDayAgeOpenForRecording;

  final Meeting _meeting;
  final AttendanceRecordRights _rights;
  final AttendanceRosterAudienceView audienceView;
  final bool _isDayOld;
  final bool _isOldDayEditingOn;

  bool get canToggleAudience =>
      _meeting.audience == MeetingAudience.personsAndServants &&
      _rights.canToggleAudience;

  AttendanceRecordingMode get mode {
    if (!_rights.canRecord(audienceView)) {
      return AttendanceRecordingMode.withoutRight;
    }
    if (!_isDayOld) return AttendanceRecordingMode.recording;

    return _isOldDayEditingOn
        ? AttendanceRecordingMode.editingOldDay
        : AttendanceRecordingMode.viewingOldDay;
  }

  @override
  List<Object?> get props => [
    _meeting,
    _rights,
    audienceView,
    _isDayOld,
    _isOldDayEditingOn,
  ];

  const AttendanceRosterAccess({
    required this._meeting,
    required this._rights,
    required this.audienceView,
    required this._isDayOld,
    this._isOldDayEditingOn = false,
  });

  factory AttendanceRosterAccess.of({
    required User? user,
    required Meeting meeting,
    required DateTime day,
  }) {
    final rights = AttendanceRecordRights.resolve(user: user, meeting: meeting);

    return AttendanceRosterAccess(
      meeting: meeting,
      rights: rights,
      audienceView: rights.initialViewFor(meeting),
      isDayOld: _isOldDay(day),
    );
  }

  AttendanceRosterAccess withUser(User? user) {
    final refreshed = _copyWith(
      rights: AttendanceRecordRights.resolve(user: user, meeting: _meeting),
    );

    final audienceView = refreshed.canToggleAudience
        ? refreshed.audienceView
        : refreshed._rights.initialViewFor(_meeting);

    return refreshed._copyWith(
      audienceView: audienceView,
      isOldDayEditingOn:
          _isOldDayEditingOn && refreshed._rights.canRecord(audienceView),
    );
  }

  bool isRecordableBy(User? user) => AttendanceRecordRights.resolve(
    user: user,
    meeting: _meeting,
  ).canRecord(audienceView);

  AttendanceRosterAccess withDay(DateTime day) =>
      _copyWith(isDayOld: _isOldDay(day), isOldDayEditingOn: false);

  AttendanceRosterAccess withOldDayEditing({required bool isOn}) =>
      _copyWith(isOldDayEditingOn: isOn && mode.offersOldDayEditing);

  AttendanceRosterAccess withAudienceToggled() =>
      _copyWith(audienceView: audienceView.toggled);

  AttendanceRosterAccess _copyWith({
    AttendanceRecordRights? rights,
    AttendanceRosterAudienceView? audienceView,
    bool? isDayOld,
    bool? isOldDayEditingOn,
  }) => AttendanceRosterAccess(
    meeting: _meeting,
    rights: rights ?? _rights,
    audienceView: audienceView ?? this.audienceView,
    isDayOld: isDayOld ?? _isDayOld,
    isOldDayEditingOn: isOldDayEditingOn ?? _isOldDayEditingOn,
  );
}
