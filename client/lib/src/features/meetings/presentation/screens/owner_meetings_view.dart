import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/attendance/domain/attendance_record_rights.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/analytics_entity_type.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/entity_relation.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_rights.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meetings_bar.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class OwnerMeetingsView extends ConsumerWidget {
  final ViewableWithID owner;
  final CreateMeeting createIntent;
  final MeetingsAnalysisSubject statisticsSubject;
  final Meeting? defaultMeeting;
  final List<Meeting>? meetings;

  Meeting? get _attendanceMeeting => [
    ?defaultMeeting,
    ...?meetings,
  ].firstWhereOrNull((meeting) => !meeting.isArchived);

  OwnerMeetingsView.ofService(Service service, {super.key})
    : owner = service,
      createIntent = CreateMeetingInService(service: service),
      statisticsSubject = ServiceAnalysisSubject(service),
      defaultMeeting = service.defaultMeeting,
      meetings = service.meetings;

  OwnerMeetingsView.ofGroup(Group group, {super.key})
    : owner = group,
      createIntent = CreateMeetingInGroup(group: group),
      statisticsSubject = GroupAnalysisSubject(group),
      defaultMeeting = group.defaultMeeting,
      meetings = group.meetings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceMeeting = _attendanceMeeting;
    final currentUser = ref.read(authBlocProvider).currentUserData;
    final mayAddMeeting = MeetingEditRights.of(currentUser)
        .mayCreateSomeMeetingFor(createIntent);

    return MeetingsBar(
      meetings: meetings,
      attendanceMeeting: attendanceMeeting,
      canRecordAttendance:
          attendanceMeeting != null &&
          _canRecordSomeoneAt(
            attendanceMeeting,
            user: currentUser,
          ),
      onOpenAttendance: (meeting) => _trackAndOpenAttendance(context, meeting),
      onOpenStatistics: () => _trackAndOpenStatistics(context),
      onOpenList: _trackListOpen,
      onMeetingTap: (meeting) => _openMeeting(context, meeting),
      onAddMeeting: mayAddMeeting
          ? () => _trackCreateTapAndOpenMeetingEditor(context)
          : null,
    );
  }

  bool _canRecordSomeoneAt(Meeting meeting, {required User? user}) =>
      AttendanceRecordRights.resolve(
        user: user,
        meeting: meeting,
      ).canRecordSomeoneAt(meeting);

  void _trackAndOpenAttendance(BuildContext context, Meeting meeting) {
    AnalyticsService.I.track(EntityAttendanceRecordOpen(owner));
    unawaited(RecordAttendanceRoute(meeting: meeting).push(context));
  }

  void _trackCreateTapAndOpenMeetingEditor(BuildContext context) {
    AnalyticsService.I.track(
      EntityRelatedCreateTap(
        owner,
        AnalyticsEntityType.meeting,
        relation: EntityRelation.child,
      ),
    );
    unawaited(EditMeetingRoute(intent: createIntent).push(context));
  }

  void _trackAndOpenStatistics(BuildContext context) {
    AnalyticsService.I.track(EntityStatisticsOpen(owner));
    unawaited(
      MeetingsAnalysisRoute(
        title: Translations.of(context).meetings.meetingDetails
            .statisticsTitle(name: owner.name),
        initialRangePreset: PastQuarterDateTimeRangePreset(),
        subject: statisticsSubject,
      ).push(context),
    );
  }

  void _trackListOpen({required bool isArchived}) => AnalyticsService.I.track(
    EntityMeetingsListOpen(owner, isArchived: isArchived),
  );

  void _openMeeting(BuildContext context, Meeting meeting) => unawaited(
    ViewMeetingRoute(id: meeting.id, meeting: meeting).push(context),
  );
}
