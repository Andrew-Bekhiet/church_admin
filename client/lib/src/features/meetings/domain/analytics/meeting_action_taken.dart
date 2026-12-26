part of 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';

final class MeetingActionTaken extends MeetingAnalyticsEvent {
  final MeetingAction action;
  final bool isSuccess;

  @override
  String get category => 'meeting';

  @override
  String get objectAction => action.analyticsName;

  @override
  Json get properties => {...super.properties, 'is_success': isSuccess};

  MeetingActionTaken(
    super.meeting, {
    required this.action,
    required this.isSuccess,
  });
}
