import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockCoreSessionManager extends Mock implements CoreSessionManager {}

void main() {
  group('CoreSessionCubit', () {
    late MockCoreSessionManager sessionManager;
    late OfflineMarkQueue offlineMarkQueue;
    final tokens = CoreSessionTokens(
      accessToken: 'access-1',
      refreshToken: 'refresh-1',
      expiresAt: DateTime.utc(2026, 12, 1, 12, 15),
      accountId: 'acc-1',
    );

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      sessionManager = MockCoreSessionManager();
      offlineMarkQueue = OfflineMarkQueue();
    });

    blocTest<CoreSessionCubit, CoreSessionState>(
      'restoring existing tokens emits CoreSessionReady',
      build: () {
        when(() => sessionManager.restore()).thenAnswer((_) async => tokens);

        return CoreSessionCubit(
          sessionManager: sessionManager,
          offlineMarkQueue: offlineMarkQueue,
        );
      },
      act: (cubit) => cubit.ensureSession(),
      expect: () => [
        const CoreSessionLoading(),
        CoreSessionReady(tokens: tokens),
      ],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'receiving user_not_provisioned during exchange emits CoreSessionNotProvisioned',
      build: () {
        when(() => sessionManager.restore()).thenAnswer((_) async => null);
        when(
          () => sessionManager.exchange(forceRefresh: false),
        ).thenThrow(
          const CoreUserNotProvisionedException(message: 'Not synced'),
        );

        return CoreSessionCubit(
          sessionManager: sessionManager,
          offlineMarkQueue: offlineMarkQueue,
        );
      },
      act: (cubit) => cubit.ensureSession(),
      expect: () => const [
        CoreSessionLoading(),
        CoreSessionNotProvisioned(),
      ],
    );

    blocTest<CoreSessionCubit, CoreSessionState>(
      'signing out clears offline marks and emits CoreSessionSignedOut',
      build: () {
        when(() => sessionManager.signOut()).thenAnswer((_) async {});

        return CoreSessionCubit(
          sessionManager: sessionManager,
          offlineMarkQueue: offlineMarkQueue,
        );
      },
      act: (cubit) async {
        await offlineMarkQueue.enqueue(
          QueuedMark(
            opId: 'op-1',
            profileId: 'p-1',
            day: '2026-12-01',
            item: 'prayer_prime',
            value: 1,
            createdAt: DateTime.utc(2026, 12, 1, 8),
          ),
        );
        await cubit.signOut();
      },
      expect: () => const [CoreSessionSignedOut()],
      verify: (_) async {
        expect(await offlineMarkQueue.readAll(), isEmpty);
      },
    );
  });
}
