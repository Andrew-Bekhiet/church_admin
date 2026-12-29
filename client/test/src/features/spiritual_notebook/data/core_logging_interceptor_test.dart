import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/logging/domain/models/logging_level.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_auth_interceptor.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_logging_interceptor.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_manager.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_storage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fake_core_server.dart';

class MockLoggingService extends Mock implements LoggingService {}

class MockCoreSessionManager extends Mock implements CoreSessionManager {}

void main() {
  group('CoreLoggingInterceptor', () {
    const servantUid = 'uid-servant-a';
    const idToken = 'firebase-id-secret';
    const bearerToken = 'access-secret';
    const markPath = '/v1/profiles/profile-1/days/2026-12-01/marks';
    const exchangePath = '/v1/auth/exchange';
    const refreshPath = '/v1/auth/refresh';
    const signOutPath = '/v1/auth/sign-out';
    const exchangedBody = {
      'access_token': 'access-exchanged-secret',
      'refresh_token': 'refresh-exchanged-secret',
      'expires_in': 900,
      'account_id': 'account-1',
    };
    const refreshedBody = {
      'access_token': 'access-refreshed-secret',
      'refresh_token': 'refresh-rotated-secret',
      'expires_in': 900,
      'account_id': 'account-1',
    };
    const markBody = {'op_id': 'op-1', 'item': 'prayer', 'value': 1};
    final baseUri = Uri.parse('https://core.example.test');
    final fixedNow = DateTime.utc(2026, 12, 1, 12);
    final expiringTokens = CoreSessionTokens(
      accessToken: 'access-expiring-secret',
      refreshToken: 'refresh-expiring-secret',
      expiresAt: fixedNow.add(const Duration(seconds: 30)),
      accountId: 'account-1',
      firebaseUid: servantUid,
    );
    const neverLogged = [
      'Authorization',
      'Bearer',
      'id_token',
      'refresh_token',
      'access_token',
    ];

    late FakeCoreServer server;
    late MockLoggingService loggingService;
    late List<LogRecord> logged;

    setUpAll(() {
      registerFallbackValue(LoggingLevel.config);
      registerFallbackValue(const LogRecord());
    });

    setUp(() {
      server = FakeCoreServer();
      logged = [];
      loggingService = MockLoggingService();
      when(() => loggingService.log(any(), any())).thenAnswer((invocation) {
        logged.add(invocation.positionalArguments[1] as LogRecord);

        return Future.value();
      });
    });

    String loggedText() => logged
        .map((record) => '${record.message} ${record.eventName} ${record.data}')
        .join('\n');

    CoreHttpClient coreHttpClient() {
      final sessionManager = MockCoreSessionManager();
      when(sessionManager.validAccessToken)
          .thenAnswer((_) async => bearerToken);
      final dio = Dio()..httpClientAdapter = server;
      dio.interceptors.addAll([
        CoreAuthInterceptor(
          dio: dio,
          sessionManager: sessionManager,
          appVersion: '2.5.0',
        ),
        CoreLoggingInterceptor(loggingService: loggingService),
      ]);

      return CoreHttpClient(
        dio: dio,
        config: CoreApiConfig(baseUri: baseUri),
      );
    }

    test('a Core call logs its method, path and status', () async {
      server.reply(markPath, [const FakeCoreReply(200, {})]);
      final client = coreHttpClient();
      addTearDown(client.dispose);

      await client.request<Map<String, dynamic>>(
        'POST',
        markPath,
        data: markBody,
      );

      expect(logged.single.data, {
        'method': 'POST',
        'path': markPath,
        'status': 200,
        'durationMs': isA<int>(),
        'requestId': null,
      });
    });

    test(
      "a Core call's log carries neither the bearer header nor the body",
      () async {
        server.reply(markPath, [FakeCoreReply.error(403, 'forbidden')]);
        final client = coreHttpClient();
        addTearDown(client.dispose);

        await expectLater(
          client.request<Map<String, dynamic>>(
            'POST',
            markPath,
            data: markBody,
          ),
          throwsA(isA<CoreForbiddenException>()),
        );

        expect(logged, isNotEmpty);
        expect(
          loggedText(),
          allOf([
            for (final secret in [...neverLogged, bearerToken, 'op-1'])
              isNot(contains(secret)),
          ]),
        );
      },
    );

    test(
      'exchanging, refreshing and signing out log no Core or Firebase token',
      () async {
        FlutterSecureStorage.setMockInitialValues({});
        final storage = CoreSessionStorage(
          storage: const FlutterSecureStorage(),
        );
        await storage.write(expiringTokens);
        server
          ..reply(refreshPath, [const FakeCoreReply(200, refreshedBody)])
          ..reply(exchangePath, [const FakeCoreReply(200, exchangedBody)])
          ..reply(signOutPath, [const FakeCoreReply(204)]);
        final dio = Dio()..httpClientAdapter = server;
        dio.interceptors.add(
          CoreLoggingInterceptor(loggingService: loggingService),
        );
        final manager = CoreSessionManager(
          dio: dio,
          config: CoreApiConfig(baseUri: baseUri),
          storage: storage,
          fetchIdToken: ({required forceRefresh}) async => idToken,
          currentFirebaseUid: () => servantUid,
        );
        addTearDown(manager.dispose);

        await withClock(Clock.fixed(fixedNow), () async {
          await manager.validAccessToken();
          await manager.exchange();
          await manager.signOut();
        });

        expect(logged, hasLength(3));
        expect(
          loggedText(),
          allOf([
            for (final secret in [
              ...neverLogged,
              idToken,
              expiringTokens.refreshToken,
              refreshedBody['access_token'],
              refreshedBody['refresh_token'],
              exchangedBody['access_token'],
              exchangedBody['refresh_token'],
            ])
              isNot(contains(secret)),
          ]),
        );
      },
    );
  });
}
