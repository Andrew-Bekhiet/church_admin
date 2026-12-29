import 'package:church_admin/church_admin.dart';

/// The people a meeting expects, from the latest request only.
class MeetingRoster {
  final MeetingsDAO _dao;

  int _latestRequestId = 0;
  List<MeetingRosterEntry> _entries = const [];
  RosterStatus _status = RosterStatus.loading;

  List<MeetingRosterEntry> get entries => _entries;
  RosterStatus get status => _status;

  MeetingRoster(this._dao);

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
