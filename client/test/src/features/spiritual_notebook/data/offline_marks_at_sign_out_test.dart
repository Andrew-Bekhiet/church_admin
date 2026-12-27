import 'dart:async';

import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_mark_queue.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_marks_at_sign_out.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/queued_mark.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fakes/fake_logging_service.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  group('OfflineMarksAtSignOut', () {
    const networkFailure = CoreNetworkException(message: 'Offline');
    final queuedMark = QueuedMark(
      opId: 'op-1',
      profileId: 'profile-1',
      day: '2026-12-01',
      item: 'morning_prayer',
      value: 1,
      createdAt: DateTime.utc(2026, 12, 1, 8),
    );

    late MockCoreNotebookApi notebookApi;
    late FakeLoggingService loggingService;
    late OfflineMarkQueue offlineMarkQueue;

    OfflineMarksAtSignOut marksAtSignOut() => OfflineMarksAtSignOut(
      offlineMarkQueue: offlineMarkQueue,
      notebookApi: notebookApi,
      loggingService: loggingService,
    );

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      notebookApi = MockCoreNotebookApi();
      loggingService = FakeLoggingService();
      offlineMarkQueue = OfflineMarkQueue();
    });

    test('sends the marks queued offline to the Core and loses none', () async {
      await offlineMarkQueue.enqueue(queuedMark);
      when(
        () => notebookApi.sendQueuedMark(queuedMark),
      ).thenAnswer((_) async => DayView.fromJson(const {}));
      final marks = marksAtSignOut();

      await marks.sendThenForget();

      verify(() => notebookApi.sendQueuedMark(queuedMark));
      expect(marks.lostAtLastSignOut, 0);
    });

    test('a queued mark the Core cannot take is counted as lost', () async {
      await offlineMarkQueue.enqueue(queuedMark);
      when(
        () => notebookApi.sendQueuedMark(queuedMark),
      ).thenThrow(networkFailure);
      final marks = marksAtSignOut();

      await marks.sendThenForget();

      expect(marks.lostAtLastSignOut, 1);
    });

    test('marks the Core is too slow to take are counted as lost', () {
      when(
        () => notebookApi.sendQueuedMark(queuedMark),
      ).thenAnswer((_) => Completer<DayView>().future);

      FakeAsync().run((async) {
        // The queue is made on the fake clock, so the sign-out waits on it.
        offlineMarkQueue = OfflineMarkQueue();
        final marks = marksAtSignOut();
        unawaited(
          offlineMarkQueue
              .enqueue(queuedMark)
              .then((_) => marks.sendThenForget()),
        );
        async.elapse(const Duration(minutes: 1));

        expect(marks.lostAtLastSignOut, 1);
      });
    });

    test('a mark that breaks the send is counted as lost', () async {
      await offlineMarkQueue.enqueue(queuedMark);
      when(
        () => notebookApi.sendQueuedMark(queuedMark),
      ).thenThrow(const FormatException('Not a day'));
      final marks = marksAtSignOut();

      await marks.sendThenForget();

      expect(marks.lostAtLastSignOut, 1);
    });

    test('a send that breaks for a reason that is not the Core is reported '
        'to the log', () async {
      await offlineMarkQueue.enqueue(queuedMark);
      when(
        () => notebookApi.sendQueuedMark(queuedMark),
      ).thenThrow(const FormatException('Not a day'));

      await marksAtSignOut().sendThenForget();

      expect(loggingService.reportedExceptions, [
        isA<LogRecord>().having(
          (record) => record.error,
          'error',
          isA<FormatException>(),
        ),
      ]);
    });

    test(
      'a mark a reconnect is still sending is not counted as lost',
      () async {
        await offlineMarkQueue.enqueue(queuedMark);
        final reconnectSend = Completer<void>();
        unawaited(
          offlineMarkQueue.sendQueuedMarksUntilFirstFailure(
            (_) => reconnectSend.future,
          ),
        );
        Timer.run(reconnectSend.complete);
        final marks = marksAtSignOut();

        await marks.sendThenForget();

        expect(marks.lostAtLastSignOut, 0);
      },
    );
  });
}
