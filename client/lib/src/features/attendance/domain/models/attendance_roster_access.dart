import 'package:church_admin/src/features/attendance/domain/attendance_record_rights.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_recording_mode.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:equatable/equatable.dart';

final class AttendanceRosterAccess with Equatable {
  static const int _lastDayAgeOpenForRecording = 7;

  static bool _isOldDay(DateTime day) =>
      CairoDay.today().daysSince(
        CairoDay(year: day.year, month: day.month, day: day.day),
      ) >
      _lastDayAgeOpenForRecording;

  final AttendanceRecordRights _rights;
  final AttendanceRosterAudienceView audienceView;
  final bool _isDayOld;
  final bool _isOldDayEditingOn;

  bool get canToggleAudience => _rights.canToggleAudience;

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
    _rights,
    audienceView,
    _isDayOld,
    _isOldDayEditingOn,
  ];

  const AttendanceRosterAccess({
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
      rights: rights,
      audienceView: rights.initialView,
      isDayOld: _isOldDay(day),
    );
  }

  AttendanceRosterAccess withUser(User? user) {
    final rights = _rights.resolvedAgainFor(user);
    final audienceView = rights.canToggleAudience
        ? this.audienceView
        : rights.initialView;

    return _copyWith(
      rights: rights,
      audienceView: audienceView,
      isOldDayEditingOn: _isOldDayEditingOn && rights.canRecord(audienceView),
    );
  }

  bool hasRecordingRight(User? user) =>
      _rights.resolvedAgainFor(user).canRecord(audienceView);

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
    rights: rights ?? _rights,
    audienceView: audienceView ?? this.audienceView,
    isDayOld: isDayOld ?? _isDayOld,
    isOldDayEditingOn: isOldDayEditingOn ?? _isOldDayEditingOn,
  );
}
