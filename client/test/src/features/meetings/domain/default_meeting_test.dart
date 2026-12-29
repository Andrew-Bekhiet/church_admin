import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const fridayMeeting = Meeting(
    id: 'meeting-1',
    name: 'اجتماع الجمعة',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
  );

  for (final (owner, pointingTo) in <(String, Meeting Function(String?))>[
    (
      'service',
      (defaultId) => fridayMeeting.copyWith(
        service: Service(
          id: 'service-1',
          name: 'خدمة ابتدائي',
          defaultMeetingId: defaultId,
        ),
      ),
    ),
    (
      'group',
      (defaultId) => fridayMeeting.copyWith(
        group: Group(
          id: 'group-1',
          name: 'كورال',
          defaultMeetingId: defaultId,
        ),
      ),
    ),
  ]) {
    test('the meeting its $owner points to is the default one', () {
      expect(pointingTo(fridayMeeting.id).isDefault, isTrue);
    });

    test('a meeting is not the default when its $owner points to another '
        'or to none', () {
      expect(
        [pointingTo('meeting-2').isDefault, pointingTo(null).isDefault],
        [false, false],
      );
    });
  }
}
