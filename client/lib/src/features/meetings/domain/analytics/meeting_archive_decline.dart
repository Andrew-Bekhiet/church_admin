part of 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';

final class MeetingArchiveDecline extends MeetingAnalyticsEvent {
  @override
  String get category => 'meeting';

  @override
  String get objectAction => 'archive_decline';

  MeetingArchiveDecline(super.meeting);
}
