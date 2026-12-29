import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_session_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_session_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_manager.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreSessionManager extends Mock implements CoreSessionManager {}

void main() {
  group('CoreSessionCubit', () {
    final tokens = CoreSessionTokens(
      accessToken: 'access-1',
      refreshToken: 'refresh-1',
      expiresAt: DateTime.utc(2026, 12, 1, 12, 15),
      accountId: 'acc-1',
      firebaseUid: 'uid-servant-a',
    );

    late MockCoreSessionManager sessionManager;
    late StreamController<CoreApiException> sessionLost;

    CoreSessionCubit buildCubit() => CoreSessionCubit(
      sessionManager: sessionManager,
      connectivity: const Stream.empty(),
    );

    setUp(() {
      sessionManager = MockCoreSessionManager();
      sessionLost = StreamController.broadcast();
      when(
        () => sessionManager.sessionLost,
      ).thenAnswer((_) => sessionLost.stream);
    });

    tearDown(() => sessionLost.close());

    group('while the Core asks to wait', () {
      const signedOutElsewhere = CoreUnauthenticatedException(
        message: 'Session ended',
      );

      late List<Future<CoreSessionTokens> Function()> exchangeAnswers;
      late Completer<CoreSessionTokens> firstExchange;
      late Completer<CoreSessionTokens> secondExchange;

      CoreRateLimitedException rateLimitedFor(int seconds) =>
          CoreRateLimitedException(
            retryAfterSeconds: seconds,
            message: 'Too many exchanges',
          );

      /// Starts an exchange, loses the session while it is under way, then
      /// opens another page, so two exchanges are under way at once. Their
      /// answers are made on the fake clock, so the test decides when they
      /// arrive.
      void startTwoExchanges(CoreSessionCubit cubit, FakeAsync async) {
        firstExchange = Completer();
        secondExchange = Completer();
        unawaited(cubit.ensureSession());
        async.flushMicrotasks();
        sessionLost.add(signedOutElsewhere);
        async.flushMicrotasks();
        unawaited(cubit.ensureSession());
        async.flushMicrotasks();
      }

      setUp(() {
        exchangeAnswers = [];
        when(
          () => sessionManager.restoreOrEndStoredSession(),
        ).thenAnswer((_) async => null);
        when(
          () => sessionManager.exchange(),
        ).thenAnswer((_) => exchangeAnswers.removeAt(0)());
      });

      blocTest<CoreSessionCubit, CoreSessionState>(
        'opening another notebook page does not ask the Core before the wait '
        'ends',
        setUp: () => exchangeAnswers.addAll([
          () async => throw rateLimitedFor(30),
          () async => tokens,
        ]),
        build: buildCubit,
        act: (cubit) => fakeAsync((async) {
          unawaited(cubit.ensureSession());
          async.elapse(const Duration(seconds: 10));
          unawaited(cubit.ensureSession());
          async.elapse(const Duration(seconds: 10));
        }),
        expect: () => [
          const CoreSessionLoading(),
          isA<CoreSessionUnavailable>(),
        ],
      );

      blocTest<CoreSessionCubit, CoreSessionState>(
        'a session that comes up during the wait stays up when the wait ends',
        setUp: () => exchangeAnswers.addAll([
          () => firstExchange.future,
          () => secondExchange.future,
          () async => tokens,
        ]),
        build: buildCubit,
        act: (cubit) => fakeAsync((async) {
          startTwoExchanges(cubit, async);
          firstExchange.completeError(rateLimitedFor(30));
          async.flushMicrotasks();
          secondExchange.complete(tokens);
          async.elapse(const Duration(minutes: 2));
        }),
        expect: () => [
          const CoreSessionLoading(),
          const CoreSessionSignedOut(),
          const CoreSessionLoading(),
          isA<CoreSessionUnavailable>(),
          CoreSessionReady(tokens: tokens),
        ],
      );

      blocTest<CoreSessionCubit, CoreSessionState>(
        'a second rate limit replaces the wait of the first, so the session '
        'loads once',
        setUp: () => exchangeAnswers.addAll([
          () => firstExchange.future,
          () => secondExchange.future,
          () async => tokens,
          () async => tokens,
        ]),
        build: buildCubit,
        act: (cubit) => fakeAsync((async) {
          startTwoExchanges(cubit, async);
          firstExchange.completeError(rateLimitedFor(60));
          async.flushMicrotasks();
          secondExchange.completeError(rateLimitedFor(1));
          async.elapse(const Duration(minutes: 2));
        }),
        expect: () => [
          const CoreSessionLoading(),
          const CoreSessionSignedOut(),
          const CoreSessionLoading(),
          isA<CoreSessionUnavailable>(),
          isA<CoreSessionUnavailable>(),
          const CoreSessionLoading(),
          CoreSessionReady(tokens: tokens),
        ],
      );
    });
  });
}
