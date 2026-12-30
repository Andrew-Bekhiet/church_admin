part of 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';

final class MeetingActionAttempt extends MeetingAnalyticsEvent {
  final MeetingAction action;
  final bool isUndo;
  final bool isSuccess;

  @override
  String get category => 'meeting';

  @override
  String get objectAction => switch (action) {
    MeetingAction.archive => 'archive',
    MeetingAction.restore => 'restore',
    MeetingAction.setDefault => 'default_set',
    MeetingAction.returnDefault => 'default_returned',
  };

  @override
  Json get properties => {
    ...super.properties,
    'is_undo': isUndo,
    'is_success': isSuccess,
  };

  MeetingActionAttempt(
    super.meeting, {
    required this.action,
    required this.isUndo,
    required this.isSuccess,
  });
}
