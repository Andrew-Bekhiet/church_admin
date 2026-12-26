import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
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
  late List<StreamController<Meeting?>> serverSubscriptions;

  setUp(() {
    dao = MockMeetingsDAO();
    logging = FakeLoggingService();
    serverSubscriptions = [];
    when(() => dao.streamSingleById(id: meeting.id)).thenAnswer((_) {
      final subscription = StreamController<Meeting?>();
      serverSubscriptions.add(subscription);
      addTearDown(subscription.close);

      return subscription.stream;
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
    act: (_) => serverSubscriptions.single.add(renamed),
    expect: () => [ViewMeetingShown(renamed)],
  );

  blocTest<ViewMeetingCubit, ViewMeetingState>(
    'a meeting the server no longer returns is reported as not found',
    build: () => cubit(openedFrom: meeting),
    act: (_) => serverSubscriptions.single.add(null),
    expect: () => [const ViewMeetingNotFound()],
  );

  blocTest<ViewMeetingCubit, ViewMeetingState>(
    'a failed first load is reported to the user and to logging',
    build: cubit,
    act: (_) => serverSubscriptions.single.addError(offline),
    expect: () => [const ViewMeetingLoadFailed()],
    verify: (_) =>
        expect(logging.reportedExceptions.single.error, same(offline)),
  );

  blocTest<ViewMeetingCubit, ViewMeetingState>(
    'a lost connection keeps the meeting that is already shown',
    build: () => cubit(openedFrom: meeting),
    act: (_) => serverSubscriptions.single.addError(offline),
    verify: (cubit) => expect(cubit.state, const ViewMeetingShown(meeting)),
  );

  blocTest<ViewMeetingCubit, ViewMeetingState>(
    'retrying a failed load shows the meeting once the server answers',
    build: cubit,
    act: (cubit) async {
      serverSubscriptions.single.addError(offline);
      await pumpEventQueue();
      cubit.retry();
      final [_, afterRetry] = serverSubscriptions;
      afterRetry.add(meeting);
    },
    expect: () => [
      const ViewMeetingLoadFailed(),
      const ViewMeetingLoading(),
      const ViewMeetingShown(meeting),
    ],
  );

  blocTest<ViewMeetingCubit, ViewMeetingState>(
    'stops listening to the server when closed',
    build: cubit,
    act: (cubit) => cubit.close(),
    verify: (_) => expect(serverSubscriptions.single.hasListener, isFalse),
  );
}
