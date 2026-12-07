import 'dart:async';
import 'dart:convert';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('OfflineMarkQueue', () {
    const storageKey = 'spiritualNotebook.offlineMarks.v1';
    late OfflineMarkQueue queue;

    final prime = QueuedMark(
      opId: 'op-prime',
      profileId: 'p-1',
      day: '2026-12-01',
      item: 'prayer_prime',
      value: 1,
      createdAt: DateTime.utc(2026, 12, 1, 8),
    );
    final bible = QueuedMark(
      opId: 'op-bible',
      profileId: 'p-1',
      day: '2026-12-01',
      item: 'bible',
      value: 2,
      createdAt: DateTime.utc(2026, 12, 1, 9),
    );

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      queue = OfflineMarkQueue();
    });

    test(
      'sends queued marks oldest first, each with its own op_id',
      () async {
        await queue.enqueue(prime);
        await queue.enqueue(bible);

        final sent = <QueuedMark>[];
        await queue.sendQueuedMarksUntilFirstFailure((mark) async {
          sent.add(mark);
        });

        expect(sent, [prime, bible]);
        expect(await queue.readAll(), isEmpty);
      },
    );

    test(
      'a later mark for the same item of the same day replaces the queued one',
      () async {
        final unticked = QueuedMark(
          opId: 'op-unticked',
          profileId: prime.profileId,
          day: prime.day,
          item: prime.item,
          value: 0,
          createdAt: DateTime.utc(2026, 12, 1, 10),
        );
        await queue.enqueue(prime);
        await queue.enqueue(bible);
        await queue.enqueue(unticked);

        expect(await queue.readAll(), [bible, unticked]);
      },
    );

    final refusedForGood = <String, CoreApiException>{
      '409 conflict': const CoreConflictException(message: 'Day closed'),
      '422 validation_failed': const CoreValidationException(
        message: 'Not in the rule',
        fields: [],
      ),
      '403 forbidden': const CoreForbiddenException(message: 'Not yours'),
      '403 feature_disabled': const CoreFeatureDisabledException(
        message: 'Notebook off',
      ),
      '404 not_found': const CoreNotFoundException(message: 'No profile'),
      '400 bad_request': const CoreServerException(
        code: 'bad_request',
        message: 'Bad request',
        statusCode: 400,
      ),
    };
    for (final MapEntry(key: name, value: refusal) in refusedForGood.entries) {
      test(
        'a mark refused for good ($name) is dropped and returned, and the '
        'marks behind it are still sent',
        () async {
          await queue.enqueue(prime);
          await queue.enqueue(bible);

          final sent = <QueuedMark>[];
          final refused = await queue.sendQueuedMarksUntilFirstFailure((
            mark,
          ) async {
            if (mark == prime) throw refusal;
            sent.add(mark);
          });

          expect(refused, [prime]);
          expect(sent, [bible]);
          expect(await queue.readAll(), isEmpty);
        },
      );
    }

    final mayPass = <String, CoreApiException>{
      'no network': const CoreNetworkException(message: 'Offline'),
      '500 internal_error': const CoreServerException(
        code: 'internal_error',
        message: 'Boom',
        statusCode: 500,
      ),
      '429 rate_limited': const CoreRateLimitedException(
        message: 'Slow down',
        retryAfterSeconds: 60,
      ),
      '401 unauthenticated': const CoreUnauthenticatedException(
        message: 'Signed out',
      ),
    };
    for (final MapEntry(key: name, value: failure) in mayPass.entries) {
      test(
        'a failure that may pass ($name) stops sending and keeps that mark '
        'and every mark behind it',
        () async {
          await queue.enqueue(prime);
          await queue.enqueue(bible);

          final refused = await queue.sendQueuedMarksUntilFirstFailure((
            mark,
          ) async {
            throw failure;
          });

          expect(refused, isEmpty);
          expect(await queue.readAll(), [prime, bible]);
        },
      );
    }

    test(
      'a second send while the first awaits sends no mark twice',
      () async {
        await queue.enqueue(prime);
        final finishSend = Completer<void>();
        final sent = <QueuedMark>[];

        final first = queue.sendQueuedMarksUntilFirstFailure((mark) {
          sent.add(mark);

          return finishSend.future;
        });
        await pumpEventQueue();
        final second = queue.sendQueuedMarksUntilFirstFailure((mark) async {
          sent.add(mark);
        });
        finishSend.complete();
        await (first, second).wait;

        expect(sent, [prime]);
      },
    );

    test(
      'a second send while the first awaits ends once the queued marks are '
      'sent',
      () async {
        await queue.enqueue(prime);
        final finishSend = Completer<void>();
        unawaited(
          queue.sendQueuedMarksUntilFirstFailure((_) => finishSend.future),
        );
        await pumpEventQueue();

        final second = queue.sendQueuedMarksUntilFirstFailure((_) async {});
        Timer.run(finishSend.complete);
        await second;

        expect(await queue.readAll(), isEmpty);
      },
    );

    test(
      'a mark queued while an earlier one is being sent goes out in the same '
      'run',
      () async {
        await queue.enqueue(prime);
        final sendStarted = Completer<void>();
        final finishSend = Completer<void>();
        final sent = <QueuedMark>[];

        final sending = queue.sendQueuedMarksUntilFirstFailure((mark) async {
          sent.add(mark);
          if (mark == prime) {
            sendStarted.complete();
            await finishSend.future;
          }
        });
        await sendStarted.future;
        await queue.enqueue(bible);
        finishSend.complete();
        await sending;

        expect(sent, [prime, bible]);
        expect(await queue.readAll(), isEmpty);
      },
    );

    test(
      'sending then clearing for a sign-out counts the marks that were lost',
      () async {
        await queue.enqueue(prime);
        await queue.enqueue(bible);

        final lost = await queue.sendQueuedMarksThenClear((mark) async {
          throw const CoreNetworkException(message: 'Offline');
        });

        expect(lost, 2);
        expect(await queue.readAll(), isEmpty);
      },
    );

    test('stored data that is not JSON reads as an empty queue', () async {
      SharedPreferences.setMockInitialValues({storageKey: '{not json'});

      expect(await OfflineMarkQueue().readAll(), isEmpty);
    });

    test('marks queued by an earlier build are still sent', () async {
      SharedPreferences.setMockInitialValues({
        'spiritual_core.offline_marks.v1': jsonEncode([prime.toJson()]),
      });

      expect(await OfflineMarkQueue().readAll(), [prime]);
    });
  });
}
