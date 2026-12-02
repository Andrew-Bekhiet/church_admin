import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  group('ServantNotebookCubit', () {
    final fixedNow = DateTime.utc(2026, 12, 1, 9);
    const day = '2026-12-01';
    const profileId = 'profile-1';

    final initialDay = DayView.fromJson(const {
      'day': day,
      'editable': true,
      'complete': false,
      'items': [
        {
          'key': 'prayer_prime',
          'type': 'check',
          'target': 1,
          'value': 0,
          'core': true,
        },
      ],
    });
    final optimisticDay = initialDay.withOptimisticMark('prayer_prime', 1);
    final serverDay = DayView.fromJson(const {
      'day': day,
      'editable': true,
      'complete': true,
      'items': [
        {
          'key': 'prayer_prime',
          'type': 'check',
          'target': 1,
          'value': 1,
          'core': true,
        },
      ],
    });

    late MockCoreNotebookApi notebookApi;
    late OfflineMarkQueue offlineQueue;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      notebookApi = MockCoreNotebookApi();
      offlineQueue = OfflineMarkQueue();
    });

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'marking an item updates the day optimistically then replaces it with the server response',
      build: () {
        when(
          () => notebookApi.markItem(
            profileId: profileId,
            day: day,
            opId: any(named: 'opId'),
            item: 'prayer_prime',
            value: 1,
          ),
        ).thenAnswer((_) async => serverDay);

        return withClock(
          Clock.fixed(fixedNow),
          () => ServantNotebookCubit(
            notebookApi: notebookApi,
            offlineQueue: offlineQueue,
          ),
        );
      },
      seed: () => ServantNotebookState(selectedDay: day, dayView: initialDay),
      act: (cubit) => cubit.markItem(
        profileId: profileId,
        itemKey: 'prayer_prime',
        value: 1,
      ),
      expect: () => [
        ServantNotebookState(selectedDay: day, dayView: optimisticDay),
        ServantNotebookState(selectedDay: day, dayView: serverDay),
      ],
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'network failure during marking enqueues the mark and increments queuedMarksCount',
      build: () {
        when(
          () => notebookApi.markItem(
            profileId: profileId,
            day: day,
            opId: any(named: 'opId'),
            item: 'prayer_prime',
            value: 1,
          ),
        ).thenThrow(const CoreNetworkException(message: 'Offline'));

        return withClock(
          Clock.fixed(fixedNow),
          () => ServantNotebookCubit(
            notebookApi: notebookApi,
            offlineQueue: offlineQueue,
          ),
        );
      },
      seed: () => ServantNotebookState(selectedDay: day, dayView: initialDay),
      act: (cubit) => withClock(
        Clock.fixed(fixedNow),
        () => cubit.markItem(
          profileId: profileId,
          itemKey: 'prayer_prime',
          value: 1,
        ),
      ),
      expect: () => [
        ServantNotebookState(selectedDay: day, dayView: optimisticDay),
        ServantNotebookState(
          selectedDay: day,
          dayView: optimisticDay,
          queuedMarksCount: 1,
        ),
      ],
      verify: (_) async {
        final queued = await offlineQueue.readAll();
        expect(queued, hasLength(1));
        expect(queued.single.profileId, profileId);
        expect(queued.single.day, day);
        expect(queued.single.item, 'prayer_prime');
        expect(queued.single.value, 1);
      },
    );
  });
}
