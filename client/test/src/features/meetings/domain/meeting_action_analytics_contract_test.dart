import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_action.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const meeting = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
    serviceId: 'service-1',
  );

  for (final (action, name) in const [
    (MeetingAction.archive, 'meeting:archive'),
    (MeetingAction.restore, 'meeting:restore'),
    (MeetingAction.setDefault, 'meeting:default_set'),
    (MeetingAction.returnDefault, 'meeting:default_returned'),
  ]) {
    test('$name says which meeting and whether it succeeded', () {
      final event = MeetingActionAttempt(
        meeting,
        action: action,
        isUndo: false,
        isSuccess: true,
      );

      expect(event.name, name);
      expect(event.properties, {
        'meeting_id': 'meeting-1',
        'service_id': 'service-1',
        'is_undo': false,
        'is_success': true,
      });
    });
  }

  test('meeting:archive_decline says which meeting', () {
    final event = MeetingArchiveDecline(meeting);

    expect(event.name, 'meeting:archive_decline');
    expect(event.properties, {
      'meeting_id': 'meeting-1',
      'service_id': 'service-1',
    });
  });

  test('an undo that failed is reported as a failed undo', () {
    final event = MeetingActionAttempt(
      meeting,
      action: MeetingAction.archive,
      isUndo: true,
      isSuccess: false,
    );

    expect(event.properties, containsPair('is_undo', true));
    expect(event.properties, containsPair('is_success', false));
  });
}
