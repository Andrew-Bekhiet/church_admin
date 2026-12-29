import 'package:church_admin/src/features/spiritual_notebook/data/core_auth_interceptor.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_manager.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fake_core_server.dart';

class MockCoreSessionManager extends Mock implements CoreSessionManager {}

void main() {
  group('CoreHttpClient', () {
    const appVersion = '2.5.0';
    const path = '/v1/profiles/profile-1/days/2026-12-01/marks';
    const staleAccessToken = 'access-stale';
    const markBody = {'op_id': 'op-1', 'item': 'prayer', 'value': 1};
    final renewedTokens = CoreSessionTokens(
      accessToken: 'access-renewed',
      refreshToken: 'refresh-renewed',
      expiresAt: DateTime.utc(2026, 12, 1, 12, 15),
      accountId: 'account-1',
      firebaseUid: 'uid-servant-a',
    );

    late FakeCoreServer server;
    late MockCoreSessionManager sessionManager;
    late CoreHttpClient client;

    setUp(() {
      server = FakeCoreServer();
      sessionManager = MockCoreSessionManager();
      when(
        () => sessionManager.validAccessToken(),
      ).thenAnswer((_) async => staleAccessToken);
      when(
        () => sessionManager.refreshUnlessAlreadyReplaced(staleAccessToken),
      ).thenAnswer((_) async => renewedTokens);

      final dio = Dio()..httpClientAdapter = server;
      dio.interceptors.add(
        CoreAuthInterceptor(
          dio: dio,
          sessionManager: sessionManager,
          appVersion: appVersion,
        ),
      );
      client = CoreHttpClient(
        dio: dio,
        config: CoreApiConfig(baseUri: Uri.parse('https://core.example.test')),
      );
    });

    tearDown(() => client.dispose());

    test(
      'every request carries the bearer token and the app version',
      () async {
        server.reply(path, [const FakeCoreReply(200, {})]);

        await client.request<Map<String, dynamic>>(
          'POST',
          path,
          data: markBody,
        );

        final headers = server.requests.single.headers;
        expect(headers['Authorization'], 'Bearer $staleAccessToken');
        expect(headers['X-App-Version'], appVersion);
      },
    );

    test(
      'an expired token is renewed and the same write is sent again once',
      () async {
        server.reply(path, [
          FakeCoreReply.error(401, 'token_expired'),
          const FakeCoreReply(200, {'saved': true}),
        ]);

        final response = await client.request<Map<String, dynamic>>(
          'POST',
          path,
          data: markBody,
        );

        expect(response.data, {'saved': true});
        final replayed = server.requests.last;
        expect(
          replayed.headers['Authorization'],
          'Bearer ${renewedTokens.accessToken}',
        );
        expect(replayed.data, markBody);
      },
    );

    test('a second 401 after the replay is surfaced, not retried', () async {
      server.reply(path, [FakeCoreReply.error(401, 'unauthenticated')]);

      await expectLater(
        client.request<Map<String, dynamic>>('GET', path),
        throwsA(isA<CoreUnauthenticatedException>()),
      );
      expect(server.requests, hasLength(2));
    });

    test('a 304 is an error unless the caller accepts it', () async {
      server.reply(path, [const FakeCoreReply(304)]);

      await expectLater(
        client.request<Map<String, dynamic>>('GET', path),
        throwsA(isA<CoreApiException>()),
      );
    });

    test('a 304 is answered when the caller accepts it', () async {
      server.reply(path, [const FakeCoreReply(304)]);

      final response = await client.request<Map<String, dynamic>>(
        'GET',
        path,
        allowNotModified: true,
      );

      expect(response.statusCode, 304);
    });

    test(
      'a feature that is off is reported without renewing the session',
      () async {
        server.reply(path, [FakeCoreReply.error(403, 'feature_disabled')]);

        await expectLater(
          client.request<Map<String, dynamic>>('GET', path),
          throwsA(isA<CoreFeatureDisabledException>()),
        );
        expect(server.requests, hasLength(1));
      },
    );

    test('a 403 forbidden tells the listeners to reload the cohorts', () async {
      server.reply(path, [FakeCoreReply.error(403, 'forbidden')]);
      final forbidden = client.forbiddenResponses.first;

      await expectLater(
        client.request<Map<String, dynamic>>('GET', path),
        throwsA(isA<CoreForbiddenException>()),
      );

      expect(await forbidden, isA<CoreForbiddenException>());
    });

    test('a session that cannot be renewed fails the request', () async {
      when(() => sessionManager.validAccessToken()).thenThrow(
        const CoreUserNotProvisionedException(message: 'Not synced'),
      );

      await expectLater(
        client.request<Map<String, dynamic>>('GET', path),
        throwsA(isA<CoreUserNotProvisionedException>()),
      );
      expect(server.requests, isEmpty);
    });
  });
}
