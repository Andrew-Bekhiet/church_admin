import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fakes/ash_responses.dart';
import '../../../../fakes/fake_ash_server.dart';

void main() {
  const mina = AshTestItem(id: 'mina', name: 'مينا');
  const settleTime = Duration(seconds: 5);

  test('the server never sees more refetches at once than the registry '
      'allows', () {
    fakeAsync((async) {
      const refetchesAtOnce = LiveQueryRegistry.maxConcurrentRefetches;
      final rows = [
        for (var index = 0; index < 2 * refetchesAtOnce; index++)
          AshTestItem(id: 'item$index', name: 'اسم $index'),
      ];
      final harness = LiveQueryHarness(
        rows,
        latency: const Duration(milliseconds: 300),
      )..goOffline();
      final subscriptions = [
        for (final row in rows)
          harness.watchEntity(row.id).listen(null, onError: (Object _) {}),
      ];
      async.elapse(settleTime);
      harness.server.maxRequestsInFlight = 0;

      harness.goOnline();
      async.elapse(settleTime);

      expect(harness.server.maxRequestsInFlight, refetchesAtOnce);

      for (final subscription in subscriptions) {
        unawaited(subscription.cancel());
      }
      harness.dispose();
    });
  });

  test('a cancelled query is no longer refetched', () {
    fakeAsync((async) {
      final harness = LiveQueryHarness([mina])..goOffline();
      final subscription = harness.watchList().listen(
        null,
        onError: (Object _) {},
      );
      async.elapse(settleTime);
      unawaited(subscription.cancel());
      async.flushMicrotasks();
      final requestsWhileListened = harness.server.requestCount;

      harness.goOnline();
      async.elapse(settleTime);

      expect(harness.server.requestCount, requestsWhileListened);

      harness.dispose();
    });
  });

  test('resyncing every live query asks the server to resend each one', () {
    fakeAsync((async) {
      final harness = LiveQueryHarness([mina]);
      final subscriptions = [
        harness.watchList().listen(null),
        harness.watchEntity(mina.id).listen(null),
      ];
      async.elapse(settleTime);

      harness.registry.requestResyncOfEveryLiveQuery();
      async.elapse(settleTime);

      expect(
        harness.liveQueriesServer.resyncedRefs,
        unorderedEquals(harness.liveQueriesServer.registeredRefs),
      );
      expect(harness.liveQueriesServer.resyncedRefs, hasLength(2));

      for (final subscription in subscriptions) {
        unawaited(subscription.cancel());
      }
      harness.dispose();
    });
  });

  group('a registration', () {
    test('the channel fails to take is sent again after a delay', () {
      fakeAsync((async) {
        final harness = LiveQueryHarness([mina]);
        harness.liveQueriesServer.failRegistrations = true;
        final emitted = <List<AshTestItem>>[];
        final subscription = harness.watchList().listen(emitted.add);
        async.elapse(settleTime);
        final registeredWhileFailing = {
          ...harness.liveQueriesServer.registrations,
        };

        harness.liveQueriesServer.failRegistrations = false;
        async.elapse(
          LiveQueryRegistry.registerRetryDelay + const Duration(seconds: 15),
        );
        final ref = harness.liveQueriesServer.registeredRefs.single;
        harness.liveQueriesServer.pushFull(ref, {
          '__typename': 'Query',
          'testItems': AshResponses.page([mina.renamed('مينا جرجس').toJson()]),
        });
        async.elapse(settleTime);

        expect(registeredWhileFailing, isEmpty);
        expect(emitted.last, [mina.renamed('مينا جرجس')]);

        unawaited(subscription.cancel());
        harness.dispose();
      });
    });

    test('the server fails to run is sent again, up to a bound, and the '
        'query turns stale', () {
      fakeAsync((async) {
        final harness = LiveQueryHarness([mina]);
        var attempts = 0;
        harness.liveQueriesServer.refusalFor = (_) {
          attempts++;

          return LiveQueriesClient.runFailedReason;
        };
        final subscription = harness.watchList().listen(null);
        async.elapse(const Duration(minutes: 1));
        final attemptsBeforeStaleRefetch = attempts;
        final requestsBeforeStale = harness.server.requestCount;

        harness
          ..goOffline()
          ..goOnline();
        async.elapse(settleTime);

        expect(
          attemptsBeforeStaleRefetch,
          LiveQueryRegistry.maxRegisterAttempts,
        );
        expect(harness.server.requestCount, greaterThan(requestsBeforeStale));

        unawaited(subscription.cancel());
        harness.dispose();
      });
    });

    test('the server fails to run once and then runs is live and not '
        'stale', () {
      fakeAsync((async) {
        final harness = LiveQueryHarness([mina]);
        var attempts = 0;
        harness.liveQueriesServer.refusalFor = (_) =>
            attempts++ == 0 ? LiveQueriesClient.runFailedReason : null;
        final subscription = harness.watchList().listen(null);
        async.elapse(const Duration(minutes: 1));
        final requestsWhenLive = harness.server.requestCount;

        harness
          ..goOffline()
          ..goOnline();
        async.elapse(settleTime);

        expect(harness.liveQueriesServer.registrations, isNotEmpty);
        expect(harness.server.requestCount, requestsWhenLive);

        unawaited(subscription.cancel());
        harness.dispose();
      });
    });

    test('is made again, once, after the connection fails with an error', () {
      fakeAsync((async) {
        final harness = LiveQueryHarness([mina]);
        final subscription = harness.watchList().listen(null);
        async.elapse(settleTime);
        final ref = harness.liveQueriesServer.registeredRefs.single;

        harness.liveQueriesServer.failConnection();
        async.elapse(const Duration(minutes: 1));

        expect(harness.liveQueriesServer.joinRefs, hasLength(2));
        expect(harness.liveQueriesServer.registrations.keys, [ref]);

        unawaited(subscription.cancel());
        harness.dispose();
      });
    });

    test('the server refuses is not sent again, and the query keeps its '
        'rows', () {
      fakeAsync((async) {
        final harness = LiveQueryHarness([mina]);
        var attempts = 0;
        harness.liveQueriesServer.refusalFor = (_) {
          attempts++;

          return 'too_many';
        };
        final emitted = <List<AshTestItem>>[];
        final subscription = harness.watchList().listen(emitted.add);

        async.elapse(const Duration(minutes: 1));

        expect(attempts, 1);
        expect(emitted.last, [mina]);

        unawaited(subscription.cancel());
        harness.dispose();
      });
    });

    test('is dropped with its results once the query is cancelled', () {
      fakeAsync((async) {
        final harness = LiveQueryHarness([mina]);
        final emitted = <List<AshTestItem>>[];
        final subscription = harness.watchList().listen(emitted.add);
        async.elapse(settleTime);
        final ref = harness.liveQueriesServer.registeredRefs.single;

        unawaited(subscription.cancel());
        async.elapse(settleTime);
        harness.liveQueriesServer.pushFull(ref, {
          '__typename': 'Query',
          'testItems': AshResponses.page([
            mina.renamed('بعد الإلغاء').toJson(),
          ]),
        });
        async.elapse(settleTime);

        expect(harness.liveQueriesServer.unregisteredRefs, [ref]);
        expect(emitted.last, [mina]);

        harness.dispose();
      });
    });
  });

  test('a result for a registration nobody holds is dropped', () {
    fakeAsync((async) {
      final harness = LiveQueryHarness([mina]);
      final emitted = <List<AshTestItem>>[];
      final subscription = harness.watchList().listen(emitted.add);
      async.elapse(settleTime);
      final emittedBeforePush = [...emitted];

      harness.liveQueriesServer.pushFull('nobody', {
        '__typename': 'Query',
        'testItems': AshResponses.page([mina.renamed('مجهول').toJson()]),
      });
      async.elapse(settleTime);

      expect(emitted, emittedBeforePush);

      unawaited(subscription.cancel());
      harness.dispose();
    });
  });
}
