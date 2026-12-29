import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/domain/attendance_record_rights.dart';

extension OpenRosterLabel on AttendanceRecordRights {
  String openRosterLabelIn(Translations texts) => canRecord(initialView)
      ? texts.meetings.meetingDetails.recordAttendance(name: meeting.name)
      : texts.meetings.meetingDetails.viewAttendance(name: meeting.name);
}
