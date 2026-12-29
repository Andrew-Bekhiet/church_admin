import 'package:church_admin/src/features/spiritual_notebook/data/core_session_manager.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_storage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:clock/clock.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

void main() {
  group('CoreSessionManager', () {
    const servantUid = 'uid-servant-a';
    const exchangePath = '/v1/auth/exchange';
    const refreshPath = '/v1/auth/refresh';
    const exchangedBody = {
      'access_token': 'access-exchanged',
      'refresh_token': 'refresh-exchanged',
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

    late FakeCoreServer server;
    late CoreSessionStorage storage;
    late CoreSessionManager manager;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      server = FakeCoreServer();
      storage = CoreSessionStorage(storage: const FlutterSecureStorage());
      manager = server.sessionManager(
        storage: storage,
        fetchIdToken: ({required forceRefresh}) async => 'firebase-id',
        currentFirebaseUid: () => servantUid,
      );
    });

    tearDown(() => manager.dispose());

    test(
      'a refresh the Core refuses with a code the app does not know exchanges '
      'again',
      () async {
        await storage.write(activeTokens);
        await manager.restoreOrEndStoredSession();
        server
          ..reply(refreshPath, [FakeCoreReply.error(400, 'bad_request')])
          ..reply(exchangePath, [const FakeCoreReply(200, exchangedBody)]);

        final renewed = await withClock(
          Clock.fixed(fixedNow),
          () => manager.refreshUnlessAlreadyReplaced(activeTokens.accessToken),
        );

        expect(renewed.accessToken, exchangedBody['access_token']);
      },
    );

    test(
      'a refresh the Core times out on keeps the tokens and does not exchange',
      () async {
        await storage.write(activeTokens);
        await manager.restoreOrEndStoredSession();
        server.reply(refreshPath, [const FakeCoreReply(408)]);

        await expectLater(
          manager.refreshUnlessAlreadyReplaced(activeTokens.accessToken),
          throwsA(isA<CoreServerException>()),
        );

        expect(await storage.read(), activeTokens);
        expect(server.requestsTo(exchangePath), isEmpty);
      },
    );

    test(
      'a session the Core grants without saying how long it lasts ends '
      'fifteen minutes later',
      () async {
        final untimedBody = {...exchangedBody}..remove('expires_in');
        server.reply(exchangePath, [FakeCoreReply(200, untimedBody)]);

        final session = await withClock(
          Clock.fixed(fixedNow),
          manager.exchange,
        );

        expect(session.expiresAt, fixedNow.add(const Duration(minutes: 15)));
      },
    );
  });
}
