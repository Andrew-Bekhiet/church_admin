import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance/domain/attendance_record_rights.dart';
import 'package:material_ui/material_ui.dart';

class OwnerMeetingsView extends StatelessWidget {
  final ViewableWithID owner;
  final MeetingsAnalysisSubject statisticsSubject;
  final Meeting? defaultMeeting;
  final List<Meeting>? meetings;

  OwnerMeetingsView.ofService(Service service, {super.key})
    : owner = service,
      statisticsSubject = ServiceAnalysisSubject(service),
      defaultMeeting = service.defaultMeeting,
      meetings = service.meetings;

  OwnerMeetingsView.ofGroup(Group group, {super.key})
    : owner = group,
      statisticsSubject = GroupAnalysisSubject(group),
      defaultMeeting = group.defaultMeeting,
      meetings = group.meetings;

  @override
  Widget build(BuildContext context) {
    return MeetingsBar(
      meetings: meetings,
      defaultMeeting: defaultMeeting,
      mayRecordAttendanceOf: _mayRecordAttendanceOf,
      onRecordAttendance: (meeting) => _recordAttendance(context, meeting),
      onOpenStatistics: () => _openStatistics(context),
      onMeetingTap: ViewableObjectService.I.onTap,
    );
  }

  bool _mayRecordAttendanceOf(Meeting meeting) =>
      AttendanceRecordRights.resolve(
        user: AuthBloc.I.currentUserData,
        meeting: meeting,
      ).canRecordSomeoneAt(meeting);

  void _recordAttendance(BuildContext context, Meeting meeting) {
    AnalyticsService.I.track(EntityAttendanceRecordOpen(owner));
    unawaited(RecordAttendanceRoute(meeting: meeting).push(context));
  }

  void _openStatistics(BuildContext context) {
    AnalyticsService.I.track(EntityStatisticsOpen(owner));
    unawaited(
      MeetingsAnalysisRoute(
        title: 'احصائيات ${owner.name}',
        initialRangePreset: PastQuarterDateTimeRangePreset(),
        subject: statisticsSubject,
      ).push(context),
    );
  }
}
