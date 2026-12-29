import 'dart:async';

import 'package:church_admin/src/features/spiritual_notebook/data/core_session_manager.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_storage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:clock/clock.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fake_core_server.dart';

class MockCoreSessionStorage extends Mock implements CoreSessionStorage {}

void main() {
  group('CoreSessionManager', () {
    const initialIdToken = 'firebase-id-initial';
    const refreshedIdToken = 'firebase-id-refreshed';
    const servantUid = 'uid-servant-a';
    const otherServantUid = 'uid-servant-b';
    const exchangePath = '/v1/auth/exchange';
    const refreshPath = '/v1/auth/refresh';
    const signOutPath = '/v1/auth/sign-out';
    const exchangedBody = {
      'access_token': 'access-exchanged',
      'refresh_token': 'refresh-exchanged',
      'expires_in': 900,
      'account_id': 'account-1',
    };
    const refreshedBody = {
      'access_token': 'access-refreshed',
      'refresh_token': 'refresh-rotated',
      'expires_in': 900,
      'account_id': 'account-1',
    };
    final fixedNow = DateTime.utc(2026, 12, 1, 12);
    final activeTokens = CoreSessionTokens(
      accessToken: 'access-active',
      refreshToken: 'refresh-active',
      expiresAt: fixedNow.add(const Duration(minutes: 10)),
      accountId: 'account-1',
      firebaseUid: servantUid,
    );
    final expiringTokens = CoreSessionTokens(
      accessToken: 'access-expiring',
      refreshToken: 'refresh-expiring',
      expiresAt: fixedNow.add(const Duration(seconds: 30)),
      accountId: 'account-1',
      firebaseUid: servantUid,
    );

    late FakeCoreServer server;
    late CoreSessionStorage storage;
    late String? signedInUid;
    late Object? idTokenFailure;
    late CoreSessionManager manager;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      server = FakeCoreServer();
      storage = CoreSessionStorage(storage: const FlutterSecureStorage());
      signedInUid = servantUid;
      idTokenFailure = null;
      manager = server.sessionManager(
        storage: storage,
        fetchIdToken: ({required forceRefresh}) async {
          if (idTokenFailure case final failure?) throw failure;

          return forceRefresh ? refreshedIdToken : initialIdToken;
        },
        currentFirebaseUid: () => signedInUid,
      );
    });

    tearDown(() => manager.dispose());

    test(
      'exchanging sends the Firebase ID token with the church-admin client app',
      () async {
        server.reply(exchangePath, [const FakeCoreReply(200, exchangedBody)]);

        await withClock(Clock.fixed(fixedNow), manager.exchange);

        expect(server.requestsTo(exchangePath).single.data, {
          'id_token': initialIdToken,
          'client_app': CoreApiConfig.churchAdminClientApp,
        });
      },
    );

    test('two exchanges at once start one Core session', () async {
      final exchangeReply = Completer<FakeCoreReply>();
      server.reply(exchangePath, [exchangeReply.future]);

      final sessions = await withClock(Clock.fixed(fixedNow), () {
        final first = manager.exchange();
        final second = manager.exchange(forceRefresh: true);
        exchangeReply.complete(const FakeCoreReply(200, exchangedBody));

        return Future.wait([first, second]);
      });

      expect(sessions.toSet(), hasLength(1));
      expect(server.requestsTo(exchangePath), hasLength(1));
    });

    test(
      'an ID token Firebase cannot fetch offline fails as an unreachable Core',
      () async {
        idTokenFailure = FirebaseAuthException(code: 'network-request-failed');

        await expectLater(
          manager.exchange(),
          throwsA(isA<CoreNetworkException>()),
        );
      },
    );

    test(
      'an ID token Firebase refuses fails as a signed-out session',
      () async {
        idTokenFailure = FirebaseAuthException(code: 'user-disabled');

        await expectLater(
          manager.exchange(),
          throwsA(isA<CoreUnauthenticatedException>()),
        );
      },
    );

    test('a session the device cannot read fails as a Core error', () async {
      final unreadableStorage = MockCoreSessionStorage();
      when(unreadableStorage.read).thenAnswer(
        (_) async => throw PlatformException(code: 'BAD_DECRYPT'),
      );
      final reader = server.sessionManager(
        storage: unreadableStorage,
        fetchIdToken: ({required forceRefresh}) async => initialIdToken,
        currentFirebaseUid: () => signedInUid,
      );
      addTearDown(reader.dispose);

      await expectLater(
        reader.restoreOrEndStoredSession(),
        throwsA(isA<CoreApiException>()),
      );
    });

    test(
      'exchanged tokens are stored for the Firebase user they were issued to',
      () async {
        server.reply(exchangePath, [const FakeCoreReply(200, exchangedBody)]);

        await withClock(Clock.fixed(fixedNow), manager.exchange);

        expect(
          await storage.read(),
          CoreSessionTokens(
            accessToken: 'access-exchanged',
            refreshToken: 'refresh-exchanged',
            expiresAt: fixedNow.add(const Duration(seconds: 900)),
            accountId: 'account-1',
            firebaseUid: servantUid,
          ),
        );
      },
    );

    test(
      'another Firebase user never restores the tokens of the previous one',
      () async {
        await storage.write(activeTokens);
        signedInUid = otherServantUid;
        server.reply(signOutPath, [const FakeCoreReply(204)]);

        final restored = await manager.restoreOrEndStoredSession();

        expect(restored, isNull);
        expect(await storage.read(), isNull);
      },
    );

    test('the same Firebase user restores his stored tokens', () async {
      await storage.write(activeTokens);

      final restored = await manager.restoreOrEndStoredSession();

      expect(restored, activeTokens);
    });

    test(
      'a token with more than a minute left is used without any request',
      () async {
        await storage.write(activeTokens);

        final accessToken = await withClock(
          Clock.fixed(fixedNow),
          manager.validAccessToken,
        );

        expect(accessToken, activeTokens.accessToken);
        expect(server.requests, isEmpty);
      },
    );

    test(
      'a token expiring within a minute is refreshed before it is used',
      () async {
        await storage.write(expiringTokens);
        server.reply(refreshPath, [const FakeCoreReply(200, refreshedBody)]);

        final accessToken = await withClock(
          Clock.fixed(fixedNow),
          manager.validAccessToken,
        );

        expect(accessToken, refreshedBody['access_token']);
        expect(
          (await storage.read())?.refreshToken,
          refreshedBody['refresh_token'],
        );
      },
    );

    test(
      'two refreshes of the same stale token send the single-use refresh token once',
      () async {
        await storage.write(activeTokens);
        await manager.restoreOrEndStoredSession();
        final refreshReply = Completer<FakeCoreReply>();
        server.reply(refreshPath, [refreshReply.future]);

        final renewed = await withClock(Clock.fixed(fixedNow), () {
          final first = manager.refreshUnlessAlreadyReplaced(
            activeTokens.accessToken,
          );
          final second = manager.refreshUnlessAlreadyReplaced(
            activeTokens.accessToken,
          );
          refreshReply.complete(const FakeCoreReply(200, refreshedBody));

          return Future.wait([first, second]);
        });

        expect(renewed.map((tokens) => tokens.accessToken).toSet(), {
          refreshedBody['access_token'],
        });
        expect(server.requestsTo(refreshPath), hasLength(1));
      },
    );

    test(
      'a refused refresh exchanges again with a fresh Firebase ID token',
      () async {
        await storage.write(activeTokens);
        await manager.restoreOrEndStoredSession();
        server
          ..reply(refreshPath, [FakeCoreReply.error(401, 'unauthenticated')])
          ..reply(exchangePath, [const FakeCoreReply(200, exchangedBody)]);

        final renewed = await withClock(
          Clock.fixed(fixedNow),
          () => manager.refreshUnlessAlreadyReplaced(activeTokens.accessToken),
        );

        expect(renewed.accessToken, exchangedBody['access_token']);
        expect(
          (server.requestsTo(exchangePath).single.data as Map)['id_token'],
          refreshedIdToken,
        );
      },
    );

    test(
      'a refresh that cannot reach the Core keeps the tokens and does not exchange',
      () async {
        await storage.write(activeTokens);
        await manager.restoreOrEndStoredSession();
        server.reply(refreshPath, [const FakeCoreReply.offline()]);

        await expectLater(
          manager.refreshUnlessAlreadyReplaced(activeTokens.accessToken),
          throwsA(isA<CoreNetworkException>()),
        );

        expect(await storage.read(), activeTokens);
        expect(server.requestsTo(exchangePath), isEmpty);
      },
    );

    test(
      'a refused refresh whose exchange is refused too deletes the tokens',
      () async {
        await storage.write(activeTokens);
        await manager.restoreOrEndStoredSession();
        server
          ..reply(refreshPath, [FakeCoreReply.error(401, 'unauthenticated')])
          ..reply(exchangePath, [FakeCoreReply.error(401, 'unauthenticated')]);

        await expectLater(
          manager.refreshUnlessAlreadyReplaced(activeTokens.accessToken),
          throwsA(isA<CoreUnauthenticatedException>()),
        );

        expect(await storage.read(), isNull);
      },
    );

    test(
      'losing the session after it was up is reported to the session state',
      () async {
        await storage.write(activeTokens);
        await manager.restoreOrEndStoredSession();
        server
          ..reply(refreshPath, [FakeCoreReply.error(401, 'unauthenticated')])
          ..reply(exchangePath, [
            FakeCoreReply.error(403, 'user_not_provisioned'),
          ]);
        final lost = manager.sessionLost.first;

        await expectLater(
          manager.refreshUnlessAlreadyReplaced(activeTokens.accessToken),
          throwsA(isA<CoreUserNotProvisionedException>()),
        );

        expect(await lost, isA<CoreUserNotProvisionedException>());
      },
    );

    test(
      'a refresh that answers after sign-out does not sign the user back in',
      () async {
        await storage.write(activeTokens);
        await manager.restoreOrEndStoredSession();
        final refreshReply = Completer<FakeCoreReply>();
        server
          ..reply(refreshPath, [refreshReply.future])
          ..reply(signOutPath, [const FakeCoreReply(204)]);

        final refresh = manager.refreshUnlessAlreadyReplaced(
          activeTokens.accessToken,
        );
        await withClock(Clock.fixed(fixedNow), manager.signOut);
        refreshReply.complete(const FakeCoreReply(200, refreshedBody));

        await expectLater(
          refresh,
          throwsA(isA<CoreUnauthenticatedException>()),
        );
        expect(await storage.read(), isNull);
        server.reply(exchangePath, [const FakeCoreReply(200, exchangedBody)]);
        expect(
          await withClock(Clock.fixed(fixedNow), manager.validAccessToken),
          exchangedBody['access_token'],
        );
      },
    );

    test(
      'signing out deletes the stored tokens before the Core answers',
      () async {
        await storage.write(activeTokens);
        final signOutReply = Completer<FakeCoreReply>();
        server.reply(signOutPath, [signOutReply.future]);

        final signingOut = withClock(Clock.fixed(fixedNow), manager.signOut);
        await pumpEventQueue();

        expect(await storage.read(), isNull);
        signOutReply.complete(const FakeCoreReply(204));
        await signingOut;
      },
    );

    test(
      'signing out with an expired access token ends the session with a refreshed one',
      () async {
        await storage.write(expiringTokens);
        server
          ..reply(refreshPath, [const FakeCoreReply(200, refreshedBody)])
          ..reply(signOutPath, [const FakeCoreReply(204)]);

        await withClock(Clock.fixed(fixedNow), manager.signOut);

        expect(
          server.requestsTo(signOutPath).single.headers['Authorization'],
          'Bearer ${refreshedBody['access_token']}',
        );
      },
    );

    test(
      'signing out without a connection still deletes the stored tokens',
      () async {
        await storage.write(activeTokens);
        server.reply(signOutPath, [const FakeCoreReply.offline()]);

        await withClock(Clock.fixed(fixedNow), manager.signOut);

        expect(await storage.read(), isNull);
        server.reply(exchangePath, [const FakeCoreReply(200, exchangedBody)]);
        expect(
          await withClock(Clock.fixed(fixedNow), manager.validAccessToken),
          exchangedBody['access_token'],
        );
      },
    );
  });
}
