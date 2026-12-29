import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const codec = AppRouteUrlCodec();
  const meeting = Meeting(
    id: 'meeting-id',
    name: 'اجتماع',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
  );
  final home = AppRoute.home;

  List<AppRoute> reopen(AppRoute route) => codec.decode(codec.encode([route]));

  test(
    "reopening the address of a meeting's page restores that page above home",
    () {
      expect(reopen(ViewMeetingRoute(id: meeting.id, meeting: meeting)), [
        home,
        ViewMeetingRoute(id: meeting.id),
      ]);
    },
  );

  test(
    'reopening the address of an edited meeting opens the page of that meeting',
    () {
      expect(
        reopen(const EditMeetingRoute(intent: UpdateMeeting(meeting: meeting))),
        [home, ViewMeetingRoute(id: meeting.id)],
      );
    },
  );

  test('reopening the address of a new meeting returns home, as it does not '
      'name whose meeting it is', () {
    const service = Service(id: 'service-id', name: 'خدمة');

    expect(
      reopen(
        const EditMeetingRoute(
          intent: CreateMeetingInService(service: service),
        ),
      ),
      [home],
    );
  });
}
