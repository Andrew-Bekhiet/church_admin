import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_core_server.dart';

class FakeUserChangesAuthRepository extends Fake implements AuthRepository {
  @override
  final Stream<AuthUser?> userChanges;

  FakeUserChangesAuthRepository({required this.userChanges});
}

void main() {
  group('Signing out of Church Admin', () {
    const servant = AuthUser(
      uid: 'uid-servant-a',
      email: 'servant@example.test',
      emailVerified: true,
      idToken: 'firebase-id',
    );
    final storedTokens = CoreSessionTokens(
      accessToken: 'access-active',
      refreshToken: 'refresh-active',
      expiresAt: DateTime.utc(2099),
      accountId: 'account-1',
      firebaseUid: servant.uid,
    );
    final queuedMark = QueuedMark(
      opId: 'op-1',
      profileId: 'profile-1',
      day: '2026-12-01',
      item: 'prayer_prime',
      value: 1,
      createdAt: DateTime.utc(2026, 12, 1, 8),
    );

    late StreamController<AuthUser?> userChanges;
    late CoreSessionStorage storage;
    late ProviderContainer container;

    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({});
      userChanges = StreamController.broadcast();
      storage = CoreSessionStorage(storage: const FlutterSecureStorage());
      await storage.write(storedTokens);
      await OfflineMarkQueue().enqueue(queuedMark);
      final server = FakeCoreServer()
        ..reply('/v1/auth/sign-out', [const FakeCoreReply(204)]);

      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeUserChangesAuthRepository(userChanges: userChanges.stream),
          ),
          coreSessionManagerProvider.overrideWithValue(
            CoreSessionManager(
              dio: Dio()..httpClientAdapter = server,
              config: CoreApiConfig(
                baseUri: Uri.parse('https://core.example.test'),
              ),
              storage: storage,
              fetchIdToken: ({required forceRefresh}) async => null,
              currentFirebaseUid: () => null,
            ),
          ),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await userChanges.close();
    });

    test(
      'deletes the Core session even when the notebook was never opened',
      () async {
        container.read(userDataWiperProvider);

        userChanges
          ..add(servant)
          ..add(null);
        await pumpEventQueue();

        expect(await storage.read(), isNull);
      },
    );

    test(
      'discards the marks queued offline, which the next user cannot send',
      () async {
        container.read(userDataWiperProvider);

        userChanges
          ..add(servant)
          ..add(null);
        await pumpEventQueue();

        expect(await OfflineMarkQueue().readAll(), isEmpty);
      },
    );
  });
}
