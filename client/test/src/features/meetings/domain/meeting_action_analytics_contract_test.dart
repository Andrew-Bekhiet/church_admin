import 'package:church_admin/church_admin.dart';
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
        isSuccess: true,
      );

      expect(event.name, name);
      expect(event.properties, {
        'meeting_id': 'meeting-1',
        'service_id': 'service-1',
        'is_success': true,
      });
    });
  }

  test('an action that failed is reported as failed', () {
    final event = MeetingActionAttempt(
      meeting,
      action: MeetingAction.archive,
      isSuccess: false,
    );

    expect(event.properties, containsPair('is_success', false));
  });
}
