import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('OfflineMarkQueue', () {
    late OfflineMarkQueue queue;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      queue = OfflineMarkQueue();
    });

    test(
      'replays queued marks in order preserving their original op_id',
      () async {
        final first = QueuedMark(
          opId: 'op-1',
          profileId: 'p-1',
          day: '2026-12-01',
          item: 'prayer_prime',
          value: 1,
          createdAt: DateTime.utc(2026, 12, 1, 8),
        );
        final second = QueuedMark(
          opId: 'op-2',
          profileId: 'p-1',
          day: '2026-12-01',
          item: 'bible',
          value: 2,
          createdAt: DateTime.utc(2026, 12, 1, 9),
        );

        await queue.enqueue(first);
        await queue.enqueue(second);

        final sentOpIds = <String>[];
        await queue.flush((mark) async {
          sentOpIds.add(mark.opId);

          return DayView.fromJson({'day': mark.day, 'editable': true});
        });

        expect(sentOpIds, ['op-1', 'op-2']);
        expect(await queue.readAll(), isEmpty);
      },
    );

    test(
      'drops marks that receive 409 conflict and keeps flushing later marks',
      () async {
        await queue.enqueue(
          QueuedMark(
            opId: 'op-old',
            profileId: 'p-1',
            day: '2026-11-28',
            item: 'prayer_prime',
            value: 1,
            createdAt: DateTime.utc(2026, 11, 28, 8),
          ),
        );
        await queue.enqueue(
          QueuedMark(
            opId: 'op-today',
            profileId: 'p-1',
            day: '2026-12-01',
            item: 'bible',
            value: 2,
            createdAt: DateTime.utc(2026, 12, 1, 9),
          ),
        );

        final sent = <String>[];
        await queue.flush((mark) async {
          if (mark.opId == 'op-old') {
            throw const CoreConflictException(message: 'Day closed');
          }
          sent.add(mark.opId);

          return DayView.fromJson({'day': mark.day, 'editable': true});
        });

        expect(sent, ['op-today']);
        expect(await queue.readAll(), isEmpty);
      },
    );

    test(
      'keeps remaining marks when a network error interrupts flushing',
      () async {
        await queue.enqueue(
          QueuedMark(
            opId: 'op-1',
            profileId: 'p-1',
            day: '2026-12-01',
            item: 'prayer_prime',
            value: 1,
            createdAt: DateTime.utc(2026, 12, 1, 8),
          ),
        );
        await queue.enqueue(
          QueuedMark(
            opId: 'op-2',
            profileId: 'p-1',
            day: '2026-12-01',
            item: 'bible',
            value: 2,
            createdAt: DateTime.utc(2026, 12, 1, 9),
          ),
        );

        await queue.flush((mark) async {
          if (mark.opId == 'op-2') {
            throw const CoreNetworkException(message: 'Offline');
          }

          return DayView.fromJson({'day': mark.day, 'editable': true});
        });

        final remaining = await queue.readAll();
        expect(remaining.map((m) => m.opId).toList(), ['op-2']);
      },
    );

    test(
      'preserves a mark enqueued while flush is awaiting an earlier send',
      () async {
        final markA = QueuedMark(
          opId: 'op-a',
          profileId: 'p-1',
          day: '2026-12-01',
          item: 'prayer_prime',
          value: 1,
          createdAt: DateTime.utc(2026, 12, 1, 8),
        );
        final markB = QueuedMark(
          opId: 'op-b',
          profileId: 'p-1',
          day: '2026-12-01',
          item: 'bible',
          value: 2,
          createdAt: DateTime.utc(2026, 12, 1, 9),
        );
        await queue.enqueue(markA);

        final sendStarted = Completer<void>();
        final finishSend = Completer<DayView>();
        final flushFuture = queue.flush((mark) {
          sendStarted.complete();

          return finishSend.future;
        });

        await sendStarted.future;
        await queue.enqueue(markB);
        finishSend.complete(
          DayView.fromJson({'day': markA.day, 'editable': true}),
        );
        await flushFuture;

        final remaining = await queue.readAll();
        expect(remaining.map((m) => m.opId).toList(), [markB.opId]);
      },
    );
  });
}
