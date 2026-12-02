import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

class _MockCoreSessionManager extends Mock implements CoreSessionManager {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uri.parse('https://example.test'));
    registerFallbackValue(Options());
  });

  group('CoreHttpClient', () {
    final baseUri = Uri.parse('https://core.example.test');
    final config = CoreApiConfig(baseUri: baseUri);
    const appVersion = '2.5.0';

    late _MockDio dio;
    late _MockCoreSessionManager sessionManager;
    late CoreHttpClient client;

    setUp(() {
      dio = _MockDio();
      sessionManager = _MockCoreSessionManager();
      client = CoreHttpClient(
        dio: dio,
        config: config,
        sessionManager: sessionManager,
        appVersion: appVersion,
      );
    });

    test(
      'attaches bearer authorization and app version headers to outgoing requests',
      () async {
        const accessToken = 'valid-access-token';
        final targetUri = baseUri.resolve('/v1/me');
        Options? capturedOptions;

        when(
          () => sessionManager.validAccessToken(),
        ).thenAnswer((_) async => accessToken);
        when(
          () => dio.requestUri<Map<String, dynamic>>(
            targetUri,
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer((invocation) async {
          capturedOptions = invocation.namedArguments[#options] as Options;

          return Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: targetUri.path),
            statusCode: 200,
            data: const {'ok': true},
          );
        });

        final response = await client.request<Map<String, dynamic>>(
          'GET',
          '/v1/me',
        );

        expect(response.statusCode, 200);
        expect(
          capturedOptions?.headers?['Authorization'],
          'Bearer $accessToken',
        );
        expect(capturedOptions?.headers?['X-App-Version'], appVersion);
      },
    );

    test(
      'refreshes the session and retries once with the new token on 401 token_expired',
      () async {
        const expiredToken = 'expired-access-token';
        const refreshedToken = 'refreshed-access-token';
        final targetUri = baseUri.resolve('/v1/me');
        final sentAuthHeaders = <String?>[];
        int attempt = 0;

        when(
          () => sessionManager.validAccessToken(),
        ).thenAnswer((_) async => expiredToken);
        when(
          () => sessionManager.refreshAfterUnauthorized(expiredToken),
        ).thenAnswer(
          (_) async => CoreSessionTokens(
            accessToken: refreshedToken,
            refreshToken: 'refresh-token-1',
            expiresAt: DateTime.utc(2026, 12, 1, 13),
            accountId: 'account-1',
          ),
        );
        when(
          () => dio.requestUri<Map<String, dynamic>>(
            targetUri,
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer((invocation) async {
          attempt++;
          final options = invocation.namedArguments[#options] as Options;
          sentAuthHeaders.add(options.headers?['Authorization']?.toString());

          if (attempt == 1) {
            throw DioException.badResponse(
              statusCode: 401,
              requestOptions: RequestOptions(path: targetUri.path),
              response: Response<Map<String, dynamic>>(
                requestOptions: RequestOptions(path: targetUri.path),
                statusCode: 401,
                data: const {
                  'error': {
                    'code': 'token_expired',
                    'message': 'Access token expired',
                  },
                },
              ),
            );
          }

          return Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: targetUri.path),
            statusCode: 200,
            data: const {'recovered': true},
          );
        });

        final response = await client.request<Map<String, dynamic>>(
          'GET',
          '/v1/me',
        );

        expect(response.statusCode, 200);
        expect(response.data, const {'recovered': true});
        expect(sentAuthHeaders, [
          'Bearer $expiredToken',
          'Bearer $refreshedToken',
        ]);
      },
    );

    test(
      'maps non-401 feature_disabled responses into CoreFeatureDisabledException without refreshing',
      () async {
        final targetUri = baseUri.resolve('/v1/me');

        when(
          () => sessionManager.validAccessToken(),
        ).thenAnswer((_) async => 'valid-token');
        when(
          () => dio.requestUri<Map<String, dynamic>>(
            targetUri,
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenThrow(
          DioException.badResponse(
            statusCode: 403,
            requestOptions: RequestOptions(path: targetUri.path),
            response: Response<Map<String, dynamic>>(
              requestOptions: RequestOptions(path: targetUri.path),
              statusCode: 403,
              data: const {
                'error': {
                  'code': 'feature_disabled',
                  'message': 'Spiritual notebook disabled',
                },
              },
            ),
          ),
        );

        await expectLater(
          () => client.request<Map<String, dynamic>>('GET', '/v1/me'),
          throwsA(
            isA<CoreFeatureDisabledException>().having(
              (exception) => exception.statusCode,
              'statusCode',
              403,
            ),
          ),
        );
        verifyNever(() => sessionManager.refreshAfterUnauthorized(any()));
      },
    );

    test(
      'returns a 304 response without throwing when allowNotModified is true',
      () async {
        final targetUri = baseUri.resolve('/v1/me');

        when(
          () => sessionManager.validAccessToken(),
        ).thenAnswer((_) async => 'valid-token');
        when(
          () => dio.requestUri<Map<String, dynamic>>(
            targetUri,
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer((invocation) async {
          final options = invocation.namedArguments[#options] as Options;
          final acceptsNotModified = options.validateStatus?.call(304) ?? false;
          if (!acceptsNotModified) {
            throw DioException.badResponse(
              statusCode: 304,
              requestOptions: RequestOptions(path: targetUri.path),
              response: Response<Map<String, dynamic>>(
                requestOptions: RequestOptions(path: targetUri.path),
                statusCode: 304,
              ),
            );
          }

          return Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: targetUri.path),
            statusCode: 304,
          );
        });

        final response = await client.request<Map<String, dynamic>>(
          'GET',
          '/v1/me',
          allowNotModified: true,
        );

        expect(response.statusCode, 304);
      },
    );
  });
}
