import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/mock_meetings_dao.dart';
import '../../../utils.dart';

void main() {
  const openMeeting = Meeting(
    id: 'open-meeting',
    name: 'مدارس الأحد',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
  );
  final archivedMeeting = openMeeting.copyWith(
    id: 'archived-meeting',
    isArchived: true,
  );

  late MockMeetingsDAO dao;

  setUp(() {
    dao = MockMeetingsDAO();
    initGlobalProviderContainer([
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
    ]);
  });

  tearDown(defaultTearDown);

  blocTest<SelectMeetingCubit, SelectMeetingState>(
    'an archived meeting cannot be selected',
    setUp: () => when(dao.streamAllInListingOrder).thenAnswer(
      (_) => PaginatableStream.simple(
        factory: (_) => Stream.value(
          PaginatableStreamResponse(data: [archivedMeeting, openMeeting]),
        ),
      ),
    ),
    build: () => SelectMeetingCubit(dao: dao),
    expect: () => const [
      SelectMeetingLoaded([openMeeting]),
    ],
  );

  blocTest<SelectMeetingCubit, SelectMeetingState>(
    'meetings that cannot be loaded show as a failure',
    setUp: () => when(dao.streamAllInListingOrder).thenAnswer(
      (_) => PaginatableStream.simple(
        factory: (_) => Stream.error(Exception('offline')),
      ),
    ),
    build: () => SelectMeetingCubit(dao: dao),
    expect: () => const [SelectMeetingLoadFailed()],
  );
}
