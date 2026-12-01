import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

class MockCoreSessionStorage extends Mock implements CoreSessionStorage {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uri.parse('https://example.test'));
    registerFallbackValue(Options());
    registerFallbackValue(
      CoreSessionTokens(
        accessToken: 'fallback-access',
        refreshToken: 'fallback-refresh',
        expiresAt: DateTime.utc(2026, 12, 1, 12),
        accountId: 'fallback-account',
      ),
    );
  });

  group('CoreSessionManager', () {
    final baseUri = Uri.parse('https://core.example.test');
    final config = CoreApiConfig(baseUri: baseUri);
    final fixedNow = DateTime.utc(2026, 12, 1, 12);

    late MockDio dio;
    late MockCoreSessionStorage storage;
    late CoreSessionTokens? storedTokens;
    late List<bool> fetchForceRefreshCalls;
    late CoreSessionManager manager;

    setUp(() {
      dio = MockDio();
      storage = MockCoreSessionStorage();
      storedTokens = null;
      fetchForceRefreshCalls = [];

      when(() => storage.read()).thenAnswer((_) async => storedTokens);
      when(() => storage.write(any())).thenAnswer((invocation) async {
        storedTokens =
            invocation.positionalArguments.first as CoreSessionTokens;
      });
      when(() => storage.clear()).thenAnswer((_) async {
        storedTokens = null;
      });

      manager = CoreSessionManager(
        dio: dio,
        config: config,
        storage: storage,
        fetchIdToken: ({required forceRefresh}) async {
          fetchForceRefreshCalls.add(forceRefresh);

          return forceRefresh ? 'firebase-id-refreshed' : 'firebase-id-initial';
        },
      );
    });

    test(
      'exchanging a Firebase ID token stores tokens and sends id_token with church-admin client_app',
      () async {
        final exchangeUri = baseUri.resolve('/v1/auth/exchange');
        when(
          () => dio.postUri<Map<String, dynamic>>(
            exchangeUri,
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: exchangeUri.path),
            statusCode: 200,
            data: const {
              'access_token': 'access-new',
              'refresh_token': 'refresh-new',
              'expires_in': 900,
              'account_id': 'account-1',
            },
          ),
        );

        final tokens = await withClock(
          Clock.fixed(fixedNow),
          () => manager.exchange(),
        );

        final expected = CoreSessionTokens(
          accessToken: 'access-new',
          refreshToken: 'refresh-new',
          expiresAt: fixedNow.add(const Duration(seconds: 900)),
          accountId: 'account-1',
        );
        expect(tokens, expected);
        expect(storedTokens, expected);
        expect(manager.currentTokens, expected);
        verify(
          () => dio.postUri<Map<String, dynamic>>(
            exchangeUri,
            data: const {
              'id_token': 'firebase-id-initial',
              'client_app': CoreApiConfig.churchAdminClientApp,
            },
            options: any(named: 'options'),
          ),
        ).called(1);
      },
    );

    test(
      'requesting a valid access token refreshes proactively when the token expires within 60 seconds',
      () async {
        storedTokens = CoreSessionTokens(
          accessToken: 'access-expiring',
          refreshToken: 'refresh-expiring',
          expiresAt: fixedNow.add(const Duration(seconds: 30)),
          accountId: 'account-1',
        );
        final refreshUri = baseUri.resolve('/v1/auth/refresh');
        when(
          () => dio.postUri<Map<String, dynamic>>(
            refreshUri,
            data: const {'refresh_token': 'refresh-expiring'},
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: refreshUri.path),
            statusCode: 200,
            data: const {
              'access_token': 'access-refreshed',
              'refresh_token': 'refresh-next',
              'expires_in': 900,
              'account_id': 'account-1',
            },
          ),
        );

        final accessToken = await withClock(
          Clock.fixed(fixedNow),
          () => manager.validAccessToken(),
        );

        expect(accessToken, 'access-refreshed');
        expect(storedTokens?.accessToken, 'access-refreshed');
        expect(storedTokens?.refreshToken, 'refresh-next');
      },
    );

    test(
      'two concurrent refreshAfterUnauthorized calls share a single refresh HTTP request',
      () async {
        storedTokens = CoreSessionTokens(
          accessToken: 'access-stale',
          refreshToken: 'refresh-stale',
          expiresAt: fixedNow.add(const Duration(minutes: 10)),
          accountId: 'account-1',
        );
        await manager.restore();

        final refreshUri = baseUri.resolve('/v1/auth/refresh');
        final responseCompleter = Completer<Response<Map<String, dynamic>>>();
        when(
          () => dio.postUri<Map<String, dynamic>>(
            refreshUri,
            data: const {'refresh_token': 'refresh-stale'},
            options: any(named: 'options'),
          ),
        ).thenAnswer((_) => responseCompleter.future);

        final results = await withClock(Clock.fixed(fixedNow), () async {
          final first = manager.refreshAfterUnauthorized('access-stale');
          final second = manager.refreshAfterUnauthorized('access-stale');

          responseCompleter.complete(
            Response<Map<String, dynamic>>(
              requestOptions: RequestOptions(path: refreshUri.path),
              statusCode: 200,
              data: const {
                'access_token': 'access-single-flight',
                'refresh_token': 'refresh-single-flight',
                'expires_in': 900,
                'account_id': 'account-1',
              },
            ),
          );

          return Future.wait([first, second]);
        });

        expect(results[0].accessToken, 'access-single-flight');
        expect(results[1].accessToken, 'access-single-flight');
        verify(
          () => dio.postUri<Map<String, dynamic>>(
            refreshUri,
            data: const {'refresh_token': 'refresh-stale'},
            options: any(named: 'options'),
          ),
        ).called(1);
      },
    );

    test(
      'refused refresh falls back to re-exchanging with forceRefresh true',
      () async {
        storedTokens = CoreSessionTokens(
          accessToken: 'access-stale',
          refreshToken: 'refresh-revoked',
          expiresAt: fixedNow.add(const Duration(minutes: 10)),
          accountId: 'account-1',
        );
        await manager.restore();

        final refreshUri = baseUri.resolve('/v1/auth/refresh');
        final exchangeUri = baseUri.resolve('/v1/auth/exchange');
        when(
          () => dio.postUri<Map<String, dynamic>>(
            refreshUri,
            data: const {'refresh_token': 'refresh-revoked'},
            options: any(named: 'options'),
          ),
        ).thenThrow(
          DioException.badResponse(
            statusCode: 401,
            requestOptions: RequestOptions(path: refreshUri.path),
            response: Response<Map<String, dynamic>>(
              requestOptions: RequestOptions(path: refreshUri.path),
              statusCode: 401,
              data: const {
                'error': {
                  'code': 'unauthenticated',
                  'message': 'Refresh token revoked',
                },
              },
            ),
          ),
        );
        when(
          () => dio.postUri<Map<String, dynamic>>(
            exchangeUri,
            data: const {
              'id_token': 'firebase-id-refreshed',
              'client_app': CoreApiConfig.churchAdminClientApp,
            },
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: exchangeUri.path),
            statusCode: 200,
            data: const {
              'access_token': 'access-reexchanged',
              'refresh_token': 'refresh-reexchanged',
              'expires_in': 900,
              'account_id': 'account-1',
            },
          ),
        );

        final tokens = await withClock(
          Clock.fixed(fixedNow),
          () => manager.refreshAfterUnauthorized('access-stale'),
        );

        expect(fetchForceRefreshCalls, [true]);
        expect(tokens.accessToken, 'access-reexchanged');
        expect(storedTokens?.accessToken, 'access-reexchanged');
      },
    );

    test(
      'signing out calls sign-out endpoint and clears storage even when network fails',
      () async {
        storedTokens = CoreSessionTokens(
          accessToken: 'access-active',
          refreshToken: 'refresh-active',
          expiresAt: fixedNow.add(const Duration(minutes: 10)),
          accountId: 'account-1',
        );
        await manager.restore();

        final signOutUri = baseUri.resolve('/v1/auth/sign-out');
        when(
          () => dio.postUri<void>(
            signOutUri,
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenThrow(
          DioException.connectionError(
            requestOptions: RequestOptions(path: signOutUri.path),
            reason: 'Offline',
          ),
        );

        await manager.signOut();

        verify(
          () => dio.postUri<void>(
            signOutUri,
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).called(1);
        expect(storedTokens, isNull);
        expect(manager.currentTokens, isNull);
      },
    );
  });
}
