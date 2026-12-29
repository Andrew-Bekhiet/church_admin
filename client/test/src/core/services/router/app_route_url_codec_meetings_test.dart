import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/app_route_url_codec.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../../../fakes/fake_logging_service.dart';

void main() {
  final codec = AppRouteUrlCodec(
    featureFlags: FakeFeatureFlagsRepo(),
    loggingService: FakeLoggingService(),
  );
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
