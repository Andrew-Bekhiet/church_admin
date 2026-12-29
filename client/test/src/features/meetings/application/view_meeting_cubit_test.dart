import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/meetings/application/view_meeting_cubit.dart';
import 'package:church_admin/src/features/meetings/application/view_meeting_state.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/mock_meetings_dao.dart';

void main() {
  const meeting = Meeting(
    id: 'meeting-1',
    name: 'مدارس الأحد',
    audience: MeetingAudience.personsAndServants,
    isArchived: false,
  );
  final renamed = meeting.copyWith(name: 'اجتماع الجمعة');
  final offline = StateError('offline');

  late MockMeetingsDAO dao;
  late FakeLoggingService logging;
  late List<StreamController<Meeting?>> serverControllers;

  setUp(() {
    dao = MockMeetingsDAO();
    logging = FakeLoggingService();
    serverControllers = [];
    when(() => dao.streamSingleById(id: meeting.id)).thenAnswer((_) {
      final controller = StreamController<Meeting?>();
      serverControllers.add(controller);
      addTearDown(controller.close);

      return controller.stream;
    });
  });

  ViewMeetingCubit cubit({Meeting? openedFrom}) => ViewMeetingCubit(
    meetingId: meeting.id,
    meeting: openedFrom,
    meetings: dao,
    loggingService: logging,
  );

  blocTest<ViewMeetingCubit, ViewMeetingState>(
    'a meeting opened by its id alone is loading until the server answers',
    build: cubit,
    verify: (cubit) => expect(cubit.state, const ViewMeetingLoading()),
  );

  blocTest<ViewMeetingCubit, ViewMeetingState>(
    'a meeting opened from a list is shown at once',
    build: () => cubit(openedFrom: meeting),
    verify: (cubit) => expect(cubit.state, const ViewMeetingShown(meeting)),
  );

  blocTest<ViewMeetingCubit, ViewMeetingState>(
    'a change on the server replaces what is shown',
    build: () => cubit(openedFrom: meeting),
    act: (_) => serverControllers.single.add(renamed),
    expect: () => [ViewMeetingShown(renamed)],
  );

  blocTest<ViewMeetingCubit, ViewMeetingState>(
    'a meeting the server no longer returns is reported as not found',
    build: () => cubit(openedFrom: meeting),
    act: (_) => serverControllers.single.add(null),
    expect: () => [const ViewMeetingNotFound()],
  );

  blocTest<ViewMeetingCubit, ViewMeetingState>(
    'a failed first load is reported to the user and to logging',
    build: cubit,
    act: (_) => serverControllers.single.addError(offline),
    expect: () => [const ViewMeetingLoadFailed()],
    verify: (_) =>
        expect(logging.reportedExceptions.single.error, same(offline)),
  );

  blocTest<ViewMeetingCubit, ViewMeetingState>(
    'a lost connection keeps the meeting that is already shown, and its next '
    'change still arrives',
    build: () => cubit(openedFrom: meeting),
    act: (_) => serverControllers.single
      ..addError(offline)
      ..add(renamed),
    expect: () => [ViewMeetingShown(renamed)],
  );

  blocTest<ViewMeetingCubit, ViewMeetingState>(
    'retrying a failed load shows the meeting once the server answers',
    build: cubit,
    act: (cubit) async {
      final loadFailed = cubit.stream.firstWhere(
        (state) => state is ViewMeetingLoadFailed,
      );
      serverControllers.single.addError(offline);
      await loadFailed;

      cubit.retryFailedLoad();
      final [_, afterRetry] = serverControllers;
      afterRetry.add(meeting);
    },
    expect: () => const [
      ViewMeetingLoadFailed(),
      ViewMeetingLoading(),
      ViewMeetingShown(meeting),
    ],
  );

  blocTest<ViewMeetingCubit, ViewMeetingState>(
    'stops listening to the server when closed',
    build: cubit,
    act: (cubit) => cubit.close(),
    verify: (_) => expect(serverControllers.single.hasListener, isFalse),
  );
}
