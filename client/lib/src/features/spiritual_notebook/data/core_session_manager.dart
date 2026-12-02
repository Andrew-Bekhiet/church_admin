import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

class CoreSessionManager {
  static const Duration _proactiveRefreshWindow = Duration(seconds: 60);

  final Dio _dio;
  final CoreApiConfig _config;
  final CoreSessionStorage _storage;
  final Future<String?> Function({required bool forceRefresh}) _fetchIdToken;
  final Uuid _uuid;

  CoreSessionTokens? _cachedTokens;
  Future<CoreSessionTokens>? _inFlightRefresh;
  int _sessionEpoch = 0;

  CoreSessionTokens? get currentTokens => _cachedTokens;

  CoreSessionManager({
    required this._dio,
    required this._config,
    required this._storage,
    required this._fetchIdToken,
    this._uuid = const Uuid(),
  });

  Future<CoreSessionTokens?> restore() async {
    final epoch = _sessionEpoch;
    final stored = await _storage.read();
    if (epoch != _sessionEpoch) return null;
    _cachedTokens = stored;

    return stored;
  }

  Future<CoreSessionTokens> exchange({bool forceRefresh = false}) async {
    if (!_config.isConfigured) {
      throw const CoreNetworkException(
        message: 'CORE_API_BASE_URL is not configured',
      );
    }

    final epoch = _sessionEpoch;
    final idToken = await _fetchIdToken(forceRefresh: forceRefresh);
    if (idToken == null || idToken.isEmpty) {
      throw const CoreUnauthenticatedException(
        message: 'No signed-in Firebase user',
      );
    }

    final uri = _config.baseUri.resolve('/v1/auth/exchange');
    try {
      final response = await _dio.postUri<Map<String, dynamic>>(
        uri,
        data: {
          'id_token': idToken,
          'client_app': _config.clientApp,
        },
        options: Options(contentType: Headers.jsonContentType),
      );

      final tokens = CoreSessionTokens.fromJson(
        response.data ?? const {},
        now: clock.now().toUtc(),
      );
      if (epoch != _sessionEpoch) {
        throw const CoreUnauthenticatedException(
          message: 'Session signed out during exchange',
        );
      }
      _cachedTokens = tokens;
      await _storage.write(tokens);

      return tokens;
    } on DioException catch (exception) {
      throw CoreErrorMapper.fromDioException(exception);
    }
  }

  Future<String> validAccessToken() async {
    final existing = _cachedTokens ?? await restore();
    if (existing == null) {
      final fresh = await _runSingleFlight(exchange);

      return fresh.accessToken;
    }

    if (existing.expiresWithin(
      _proactiveRefreshWindow,
      now: clock.now().toUtc(),
    )) {
      final refreshed = await refreshAfterUnauthorized(existing.accessToken);

      return refreshed.accessToken;
    }

    return existing.accessToken;
  }

  Future<CoreSessionTokens> refreshAfterUnauthorized(String failedAccessToken) {
    final cached = _cachedTokens;
    if (cached != null &&
        cached.accessToken != failedAccessToken &&
        !cached.expiresWithin(
          _proactiveRefreshWindow,
          now: clock.now().toUtc(),
        )) {
      return Future.value(cached);
    }

    return _runSingleFlight(() => _refreshOrReexchange(cached));
  }

  Future<void> signOut() async {
    _sessionEpoch++;
    final tokens = _cachedTokens ?? await _storage.read();
    _cachedTokens = null;
    if (tokens != null && _config.isConfigured) {
      final uri = _config.baseUri.resolve('/v1/auth/sign-out');
      try {
        await _dio.postUri<void>(
          uri,
          data: {'op_id': _uuid.v4()},
          options: Options(
            contentType: Headers.jsonContentType,
            headers: {'Authorization': 'Bearer ${tokens.accessToken}'},
          ),
        );
      } on DioException {
        _cachedTokens = null;
      }
    }

    await _storage.clear();
  }

  Future<CoreSessionTokens> _runSingleFlight(
    Future<CoreSessionTokens> Function() action,
  ) {
    final pending = _inFlightRefresh;
    if (pending != null) return pending;

    final future = action().whenComplete(() {
      _inFlightRefresh = null;
    });
    _inFlightRefresh = future;

    return future;
  }

  Future<CoreSessionTokens> _refreshOrReexchange(
    CoreSessionTokens? tokens,
  ) async {
    if (tokens == null) {
      return exchange(forceRefresh: true);
    }

    final epoch = _sessionEpoch;
    final uri = _config.baseUri.resolve('/v1/auth/refresh');
    try {
      final response = await _dio.postUri<Map<String, dynamic>>(
        uri,
        data: {'refresh_token': tokens.refreshToken},
        options: Options(contentType: Headers.jsonContentType),
      );

      final next = CoreSessionTokens.fromJson(
        response.data ?? const {},
        now: clock.now().toUtc(),
      );
      if (epoch != _sessionEpoch) {
        throw const CoreUnauthenticatedException(
          message: 'Session signed out during refresh',
        );
      }
      _cachedTokens = next;
      await _storage.write(next);

      return next;
    } on DioException catch (exception) {
      if (epoch != _sessionEpoch) {
        throw const CoreUnauthenticatedException(
          message: 'Session signed out during refresh',
        );
      }
      final mapped = CoreErrorMapper.fromDioException(exception);
      if (mapped is CoreNetworkException || mapped is CoreServerException) {
        throw mapped;
      }

      try {
        return await exchange(forceRefresh: true);
      } on CoreApiException {
        _cachedTokens = null;
        await _storage.clear();
        rethrow;
      }
    }
  }
}
