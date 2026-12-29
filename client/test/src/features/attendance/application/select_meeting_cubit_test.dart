import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/features/attendance/application/select_meeting_cubit.dart';
import 'package:church_admin/src/features/attendance/application/select_meeting_state.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/mock_meetings_dao.dart';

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

  setUp(() => dao = MockMeetingsDAO());

  tearDown(resetMocktailState);

  blocTest<SelectMeetingCubit, SelectMeetingState>(
    'an archived meeting cannot be selected',
    setUp: () => when(dao.streamAllInListingOrder).thenAnswer(
      (_) => PaginatableStream.simple(
        factory: (_) => Stream.value(
          PaginatableStreamResponse(data: [archivedMeeting, openMeeting]),
        ),
      ),
    ),
    build: () => SelectMeetingCubit(
      meetingsDao: dao,
      loggingService: FakeLoggingService(),
    ),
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
    build: () => SelectMeetingCubit(
      meetingsDao: dao,
      loggingService: FakeLoggingService(),
    ),
    expect: () => const [SelectMeetingLoadFailed()],
  );
}
