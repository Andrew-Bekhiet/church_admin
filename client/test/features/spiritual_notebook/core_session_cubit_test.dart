import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockCoreSessionManager extends Mock implements CoreSessionManager {}

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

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
    final queuedMark = QueuedMark(
      opId: 'op-1',
      profileId: 'profile-1',
      day: '2026-12-01',
      item: 'morning_prayer',
      value: 1,
      createdAt: DateTime.utc(2026, 12, 1, 8),
    );

    late MockCoreSessionManager sessionManager;
    late MockCoreNotebookApi notebookApi;
    late OfflineMarkQueue offlineMarkQueue;
    late StreamController<CoreApiException> sessionLost;

    CoreSessionCubit buildCubit() => CoreSessionCubit(
      sessionManager: sessionManager,
      notebookApi: notebookApi,
      offlineMarkQueue: offlineMarkQueue,
    );

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      notebookApi = MockCoreNotebookApi();
      offlineMarkQueue = OfflineMarkQueue();
      sessionManager = MockCoreSessionManager();
      sessionLost = StreamController.broadcast();
      when(
        () => sessionManager.sessionLost,
      ).thenAnswer((_) => sessionLost.stream);
    });

    tearDown(() => sessionLost.close());

    blocTest<CoreSessionCubit, CoreSessionState>(
      'restoring existing tokens shows the notebook',
      setUp: () => when(
        () => sessionManager.restore(),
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
        when(() => sessionManager.restore()).thenAnswer((_) async => null);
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
        when(() => sessionManager.restore()).thenAnswer((_) async => null);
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
        when(() => sessionManager.restore()).thenAnswer((_) async => null);
        when(() => sessionManager.exchange()).thenThrow(networkFailure);
      },
      build: buildCubit,
      act: (cubit) => cubit.ensureSession(),
      expect: () => [
        const CoreSessionLoading(),
        CoreSessionUnavailable(message: networkFailure.userMessage),
      ],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'opening the notebook again while the session loads loads it once',
      setUp: () => when(
        () => sessionManager.restore(),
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
        () => sessionManager.restore(),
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
          () => sessionManager.exchange(),
        ).thenAnswer((_) => answers.removeAt(0)());
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.signedIn();
        await cubit.signedIn();
      },
      wait: const Duration(milliseconds: 1100),
      expect: () => [
        const CoreSessionLoading(),
        isA<CoreSessionUnavailable>(),
        const CoreSessionLoading(),
        CoreSessionReady(tokens: tokens),
      ],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'signing out sends the marks queued offline to the Core first',
      setUp: () async {
        await offlineMarkQueue.enqueue(queuedMark);
        when(
          () => notebookApi.sendQueuedMark(queuedMark),
        ).thenAnswer((_) async => DayView.fromJson(const {}));
      },
      build: buildCubit,
      act: (cubit) async =>
          expect(await cubit.sendQueuedMarksBeforeSignOut(), 0),
      verify: (_) => verify(() => notebookApi.sendQueuedMark(queuedMark)),
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'a queued mark the Core cannot take at sign-out is counted as lost',
      setUp: () async {
        await offlineMarkQueue.enqueue(queuedMark);
        when(
          () => notebookApi.sendQueuedMark(queuedMark),
        ).thenThrow(networkFailure);
      },
      build: buildCubit,
      act: (cubit) async =>
          expect(await cubit.sendQueuedMarksBeforeSignOut(), 1),
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'a mark a reconnect is still sending at sign-out is not counted as lost',
      setUp: () async {
        await offlineMarkQueue.enqueue(queuedMark);
        final reconnectSend = Completer<void>();
        unawaited(
          offlineMarkQueue.sendQueuedMarksUntilFirstFailure(
            (_) => reconnectSend.future,
          ),
        );
        Timer.run(reconnectSend.complete);
      },
      build: buildCubit,
      act: (cubit) async =>
          expect(await cubit.sendQueuedMarksBeforeSignOut(), 0),
    );
  });
}
