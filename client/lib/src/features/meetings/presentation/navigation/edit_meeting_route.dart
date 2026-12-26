part of 'package:church_admin/src/core/services/router/app_route.dart';

class EditMeetingRoute extends HomeChildRoute {
  static const String routePath = '/edit_meeting';

  final MeetingEditIntent intent;

  @override
  String get path => routePath;

  @override
  Json get analyticsProperties => switch (intent) {
    CreateMeetingInService(:final service) => {
      'intent_kind': 'inService',
      'service_id': service.id,
    },
    CreateMeetingInGroup(:final group) => {
      'intent_kind': 'inGroup',
      'group_id': group.id,
    },
    UpdateMeeting(:final meeting) => {
      'intent_kind': 'update',
      'meeting_id': meeting.id,
    },
  };

  @override
  List<Object?> get props => [intent];

  const EditMeetingRoute({required this.intent});

  @override
  Widget build(BuildContext context) => EditMeetingScreen(intent: intent);
}
