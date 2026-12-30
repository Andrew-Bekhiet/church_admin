import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';

/// The people a meeting expects, from the latest request only.
class MeetingRoster {
  final MeetingsDAO _dao;

  int _latestRequestId = 0;
  List<MeetingRosterEntry> _entries = const [];
  RosterStatus _status = RosterStatus.loading;

  List<MeetingRosterEntry> get entries => _entries;

  MeetingRoster(this._dao);

  RosterStatus statusWhile({required bool isWaitingForRecords}) =>
      _status == RosterStatus.ready && isWaitingForRecords
      ? RosterStatus.loading
      : _status;

  void markFailed() => _status = RosterStatus.error;

  void markLoading() {
    _status = RosterStatus.loading;
    _entries = const [];
  }

  Future<void> loadOf(Meeting meeting, {required bool groupByStudyYear}) async {
    final requestId = ++_latestRequestId;

    final entries = await _dao.getMeetingRoster(
      meetingId: meeting.id,
      groupByStudyYear: groupByStudyYear,
    );
    if (requestId != _latestRequestId) return;

    _entries = entries;
    _status = RosterStatus.ready;
  }
}
