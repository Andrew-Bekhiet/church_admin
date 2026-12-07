import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:fake_async/fake_async.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fakes/fake_logging_service.dart';
import '../support/fake_core_server.dart';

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
    late FakeAsync fakeTime;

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
      fakeTime = FakeAsync();
      when(
        () => sessionManager.sessionLost,
      ).thenAnswer((_) => sessionLost.stream);
    });

    tearDown(() => sessionLost.close());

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
      'marks the Core is too slow to take at sign-out are counted as lost',
      setUp: () => when(
        () => notebookApi.sendQueuedMark(queuedMark),
      ).thenAnswer((_) => Completer<DayView>().future),
      // The queue is made on the fake clock, so the sign-out waits on it.
      build: () => fakeTime.run((_) {
        offlineMarkQueue = OfflineMarkQueue();

        return buildCubit();
      }),
      act: (cubit) => fakeTime.run((async) {
        int? lost;
        unawaited(
          offlineMarkQueue
              .enqueue(queuedMark)
              .then((_) => cubit.sendQueuedMarksBeforeSignOut())
              .then((count) => lost = count),
        );
        async.elapse(const Duration(minutes: 1));

        expect(lost, 1);
      }),
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'a mark that breaks the send at sign-out is counted as lost',
      setUp: () async {
        initGlobalProviderContainer([
          loggingServiceProvider.overrideWithValue(FakeLoggingService()),
        ]);
        await offlineMarkQueue.enqueue(queuedMark);
        when(
          () => notebookApi.sendQueuedMark(queuedMark),
        ).thenThrow(const FormatException('Not a day'));
      },
      build: buildCubit,
      act: (cubit) async =>
          expect(await cubit.sendQueuedMarksBeforeSignOut(), 1),
      tearDown: resetGlobalProviderContainer,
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

  group('CoreSessionCubit with the Core', () {
    const servantUid = 'uid-servant-a';
    const exchangePath = '/v1/auth/exchange';
    const exchangedBody = {
      'access_token': 'access-exchanged',
      'refresh_token': 'refresh-exchanged',
      'expires_in': 900,
      'account_id': 'account-1',
    };
    const networkFailure = CoreNetworkException(message: 'Offline');

    late FakeCoreServer server;
    late Object? idTokenFailure;
    late CoreSessionManager sessionManager;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      server = FakeCoreServer()
        ..reply(exchangePath, [const FakeCoreReply(200, exchangedBody)]);
      idTokenFailure = null;
      sessionManager = server.sessionManager(
        fetchIdToken: ({required forceRefresh}) async {
          if (idTokenFailure case final failure?) throw failure;

          return 'firebase-id';
        },
        currentFirebaseUid: () => servantUid,
      );
    });

    tearDown(() => sessionManager.dispose());

    CoreSessionCubit buildCubit() => CoreSessionCubit(
      sessionManager: sessionManager,
      notebookApi: MockCoreNotebookApi(),
      offlineMarkQueue: OfflineMarkQueue(),
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'retrying while Firebase cannot fetch an ID token offers the retry again',
      setUp: () => idTokenFailure = FirebaseAuthException(
        code: 'network-request-failed',
      ),
      build: buildCubit,
      seed: () => const CoreSessionUnavailable(error: networkFailure),
      act: (cubit) => cubit.retry(),
      expect: () => [
        const CoreSessionLoading(),
        isA<CoreSessionUnavailable>(),
      ],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'a double tap on retry starts one Core session',
      build: buildCubit,
      seed: () => const CoreSessionUnavailable(error: networkFailure),
      act: (cubit) => Future.wait([
        cubit.retry(),
        cubit.retry(),
      ]),
      verify: (_) => expect(server.requestsTo(exchangePath), hasLength(1)),
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'an exchange answer the app cannot read offers the retry instead of '
      'loading forever',
      setUp: () {
        final unreadableBody = {...exchangedBody}..['expires_in'] = 'soon';
        server.reply(exchangePath, [FakeCoreReply(200, unreadableBody)]);
      },
      build: buildCubit,
      act: (cubit) => cubit.ensureSession(),
      expect: () => [
        const CoreSessionLoading(),
        isA<CoreSessionUnavailable>(),
      ],
    );
  });
}
