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
    const networkFailure = CoreNetworkException(message: 'Offline');

    late MockCoreSessionManager sessionManager;
    late StreamController<CoreApiException> sessionLost;
    late StreamController<bool> connectivity;

    CoreSessionCubit buildCubit() => CoreSessionCubit(
      sessionManager: sessionManager,
      connectivity: connectivity.stream,
    );

    setUp(() {
      sessionManager = MockCoreSessionManager();
      sessionLost = StreamController.broadcast();
      connectivity = StreamController.broadcast();
      when(
        () => sessionManager.sessionLost,
      ).thenAnswer((_) => sessionLost.stream);
    });

    tearDown(() async {
      await sessionLost.close();
      await connectivity.close();
    });

    /// The phone loses its network, then finds it again.
    Future<void> reconnect() async {
      connectivity
        ..add(false)
        ..add(true);
      await pumpEventQueue();
    }

    blocTest<CoreSessionCubit, CoreSessionState>(
      'restoring existing tokens shows the notebook',
      setUp: () => when(
        () => sessionManager.restoreOrEndStoredSession(),
      ).thenAnswer((_) async => tokens),
      build: buildCubit,
      act: (cubit) => cubit.ensureSession(),
      expect: () => [
        const CoreSessionLoading(),
        CoreSessionReady(tokens: tokens),
      ],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'a user the Core has not synced yet is told his account is being prepared',
      setUp: () {
        when(() => sessionManager.restoreOrEndStoredSession())
            .thenAnswer((_) async => null);
        when(() => sessionManager.exchange()).thenThrow(
          const CoreUserNotProvisionedException(message: 'Not synced'),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.ensureSession(),
      expect: () => const [CoreSessionLoading(), CoreSessionNotProvisioned()],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'a refused exchange signs the user out of the notebook',
      setUp: () {
        when(() => sessionManager.restoreOrEndStoredSession())
            .thenAnswer((_) async => null);
        when(() => sessionManager.exchange()).thenThrow(
          const CoreUnauthenticatedException(message: 'Account disabled'),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.ensureSession(),
      expect: () => const [CoreSessionLoading(), CoreSessionSignedOut()],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'an unreachable Core shows the notebook as unavailable',
      setUp: () {
        when(() => sessionManager.restoreOrEndStoredSession())
            .thenAnswer((_) async => null);
        when(() => sessionManager.exchange()).thenThrow(networkFailure);
      },
      build: buildCubit,
      act: (cubit) => cubit.ensureSession(),
      expect: () => [
        const CoreSessionLoading(),
        const CoreSessionUnavailable(error: networkFailure),
      ],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'a session that cannot be restored shows the notebook as unavailable',
      setUp: () => when(
        () => sessionManager.restoreOrEndStoredSession(),
      ).thenAnswer((_) async => throw networkFailure),
      build: buildCubit,
      act: (cubit) => cubit.ensureSession(),
      expect: () => [
        const CoreSessionLoading(),
        const CoreSessionUnavailable(error: networkFailure),
      ],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'a session the Core was out of reach for is asked for again once the '
      'network comes back',
      setUp: () => when(
        () => sessionManager.restoreOrEndStoredSession(),
      ).thenAnswer((_) async => tokens),
      build: buildCubit,
      seed: () => const CoreSessionUnavailable(error: networkFailure),
      act: (_) => reconnect(),
      expect: () => [
        const CoreSessionLoading(),
        CoreSessionReady(tokens: tokens),
      ],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'the network coming back leaves a user the Core has not synced as he is',
      build: buildCubit,
      seed: () => const CoreSessionNotProvisioned(),
      act: (_) => reconnect(),
      expect: () => const <CoreSessionState>[],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'opening the notebook again while the session loads loads it once',
      setUp: () => when(
        () => sessionManager.restoreOrEndStoredSession(),
      ).thenAnswer((_) async => tokens),
      build: buildCubit,
      act: (cubit) =>
          Future.wait([cubit.ensureSession(), cubit.ensureSession()]),
      expect: () => [
        const CoreSessionLoading(),
        CoreSessionReady(tokens: tokens),
      ],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'a restore that ends after sign-out does not show the previous session',
      setUp: () => when(
        () => sessionManager.restoreOrEndStoredSession(),
      ).thenAnswer((_) async => tokens),
      build: buildCubit,
      act: (cubit) {
        unawaited(cubit.ensureSession());
        cubit.reset();
      },
      expect: () => const [CoreSessionLoading(), CoreSessionInitial()],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'losing the session after it was up shows that the account is being prepared',
      build: buildCubit,
      seed: () => CoreSessionReady(tokens: tokens),
      act: (cubit) => sessionLost.add(
        const CoreUserNotProvisionedException(message: 'Unprovisioned'),
      ),
      expect: () => const [CoreSessionNotProvisioned()],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'a disabled account loses the session after it was up',
      build: buildCubit,
      seed: () => CoreSessionReady(tokens: tokens),
      act: (cubit) => sessionLost.add(
        const CoreUnauthenticatedException(message: 'Account disabled'),
      ),
      expect: () => const [CoreSessionSignedOut()],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'a second tap on retry while the session loads changes nothing',
      setUp: () {
        final answers = [
          tokens,
          CoreSessionTokens(
            accessToken: 'access-2',
            refreshToken: 'refresh-2',
            expiresAt: tokens.expiresAt,
            accountId: tokens.accountId,
            firebaseUid: tokens.firebaseUid,
          ),
        ];
        when(
          () => sessionManager.exchange(forceRefresh: true),
        ).thenAnswer((_) async => answers.removeAt(0));
      },
      build: buildCubit,
      seed: () => const CoreSessionUnavailable(error: networkFailure),
      act: (cubit) => Future.wait([cubit.retry(), cubit.retry()]),
      expect: () => [
        const CoreSessionLoading(),
        CoreSessionReady(tokens: tokens),
      ],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'a rate-limited exchange is tried again after the wait the Core asked for',
      setUp: () {
        final answers = <Future<CoreSessionTokens> Function()>[
          () async => throw const CoreRateLimitedException(
            retryAfterSeconds: 1,
            message: 'Too many exchanges',
          ),
          () async => tokens,
        ];
        when(
          () => sessionManager.exchange(forceRefresh: true),
        ).thenAnswer((_) => answers.removeAt(0)());
      },
      build: buildCubit,
      seed: () => const CoreSessionUnavailable(error: networkFailure),
      act: (cubit) => fakeAsync((async) {
        unawaited(cubit.retry());
        async.flushMicrotasks();
        unawaited(cubit.retry());
        async.elapse(const Duration(seconds: 1));
      }),
      expect: () => [
        const CoreSessionLoading(),
        isA<CoreSessionUnavailable>(),
        const CoreSessionLoading(),
        CoreSessionReady(tokens: tokens),
      ],
    );
  });
}
