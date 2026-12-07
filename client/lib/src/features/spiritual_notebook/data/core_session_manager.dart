import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

class CoreSessionManager {
  static const Duration _proactiveRefreshWindow = Duration(seconds: 60);
  static const Duration _signOutTimeout = Duration(seconds: 10);

  final Dio _dio;
  final CoreApiConfig _config;
  final CoreSessionStorage _storage;
  final Future<String?> Function({required bool forceRefresh}) _fetchIdToken;
  final String? Function() _currentFirebaseUid;
  final Uuid _uuid;
  final StreamController<CoreApiException> _sessionLostController =
      StreamController.broadcast();

  CoreSessionTokens? _cachedTokens;
  Future<CoreSessionTokens>? _inFlightRenewal;
  int _sessionEpoch = 0;

  CoreSessionTokens? get currentTokens => _cachedTokens;

  Stream<CoreApiException> get sessionLost => _sessionLostController.stream;

  CoreSessionManager({
    required this._dio,
    required this._config,
    required this._storage,
    required this._fetchIdToken,
    required this._currentFirebaseUid,
    this._uuid = const Uuid(),
  });

  Future<CoreSessionTokens?> restore() async {
    final epoch = _sessionEpoch;
    final stored = await _storage.read();
    if (epoch != _sessionEpoch || stored == null) return null;

    final currentUid = _currentFirebaseUid();
    if (currentUid == null) return null;
    if (!stored.isIssuedTo(currentUid)) {
      await _storage.clear();
      unawaited(_tryEndServerSession(stored));

      return null;
    }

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
    final firebaseUid = _currentFirebaseUid();
    final idToken = await _fetchIdToken(forceRefresh: forceRefresh);
    if (firebaseUid == null || idToken == null || idToken.isEmpty) {
      throw const CoreUnauthenticatedException(
        message: 'No signed-in Firebase user',
      );
    }

    final response = await _post<Map<String, dynamic>>(
      '/v1/auth/exchange',
      data: {'id_token': idToken, 'client_app': _config.clientApp},
    );
    final tokens = CoreSessionTokens.fromJson(
      response.data ?? const {},
      now: clock.now().toUtc(),
      firebaseUid: firebaseUid,
    );
    await _store(tokens, epoch: epoch);

    return tokens;
  }

  Future<String> validAccessToken() async {
    final existing = _cachedTokensOfCurrentUser() ?? await restore();
    if (existing == null) {
      final fresh = await _runSingleFlight(
        () => _exchangeOrReportLostSession(forceRefresh: false),
      );

      return fresh.accessToken;
    }

    if (existing.expiresWithin(
      _proactiveRefreshWindow,
      now: clock.now().toUtc(),
    )) {
      final renewed = await refreshUnlessAlreadyReplaced(existing.accessToken);

      return renewed.accessToken;
    }

    return existing.accessToken;
  }

  Future<CoreSessionTokens> refreshUnlessAlreadyReplaced(
    String staleAccessToken,
  ) {
    final cached = _cachedTokensOfCurrentUser();
    if (cached != null &&
        cached.accessToken != staleAccessToken &&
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
    await _storage.clear();

    if (tokens != null) await _tryEndServerSession(tokens);
  }

  CoreSessionTokens? _cachedTokensOfCurrentUser() {
    final cached = _cachedTokens;
    if (cached == null || !cached.isIssuedTo(_currentFirebaseUid())) {
      return null;
    }

    return cached;
  }

  Future<CoreSessionTokens> _runSingleFlight(
    Future<CoreSessionTokens> Function() renew,
  ) {
    final pending = _inFlightRenewal;
    if (pending != null) return pending;

    final future = renew().whenComplete(() => _inFlightRenewal = null);
    _inFlightRenewal = future;

    return future;
  }

  Future<CoreSessionTokens> _refreshOrReexchange(
    CoreSessionTokens? tokens,
  ) async {
    if (tokens == null) return _exchangeOrReportLostSession(forceRefresh: true);

    final epoch = _sessionEpoch;
    try {
      final next = await _refresh(tokens);
      await _store(next, epoch: epoch);

      return next;
    } on CoreApiException catch (exception) {
      if (epoch != _sessionEpoch) {
        throw const CoreUnauthenticatedException(
          message: 'Session signed out during refresh',
        );
      }
      if (exception.isTransient) rethrow;

      return _exchangeOrReportLostSession(forceRefresh: true);
    }
  }

  Future<CoreSessionTokens> _exchangeOrReportLostSession({
    required bool forceRefresh,
  }) async {
    final epoch = _sessionEpoch;
    try {
      return await exchange(forceRefresh: forceRefresh);
    } on CoreApiException catch (exception) {
      if (epoch != _sessionEpoch) rethrow;

      _cachedTokens = null;
      await _storage.clear();
      if (!exception.isTransient) _sessionLostController.add(exception);
      rethrow;
    }
  }

  Future<CoreSessionTokens> _refresh(CoreSessionTokens tokens) async {
    final response = await _post<Map<String, dynamic>>(
      '/v1/auth/refresh',
      data: {'refresh_token': tokens.refreshToken},
    );

    return CoreSessionTokens.fromJson(
      response.data ?? const {},
      now: clock.now().toUtc(),
      firebaseUid: tokens.firebaseUid,
    );
  }

  Future<void> _store(CoreSessionTokens tokens, {required int epoch}) async {
    if (epoch != _sessionEpoch) {
      throw const CoreUnauthenticatedException(
        message: 'Session signed out while it was being renewed',
      );
    }

    _cachedTokens = tokens;
    await _storage.write(tokens);
  }

  Future<void> _tryEndServerSession(CoreSessionTokens tokens) async {
    if (!_config.isConfigured) return;

    try {
      final live =
          tokens.expiresWithin(
            _proactiveRefreshWindow,
            now: clock.now().toUtc(),
          )
          ? await _refresh(tokens)
          : tokens;
      await _post<void>(
        '/v1/auth/sign-out',
        data: {'op_id': _uuid.v4()},
        accessToken: live.accessToken,
        timeout: _signOutTimeout,
      );
    } on CoreApiException {
      return;
    }
  }

  Future<Response<T>> _post<T>(
    String path, {
    required Map<String, Object?> data,
    String? accessToken,
    Duration? timeout,
  }) async {
    try {
      return await _dio.postUri<T>(
        _config.baseUri.resolve(path),
        data: data,
        options: Options(
          contentType: Headers.jsonContentType,
          sendTimeout: timeout,
          receiveTimeout: timeout,
          headers: {
            if (accessToken != null) 'Authorization': 'Bearer $accessToken',
          },
        ),
      );
    } on DioException catch (exception) {
      throw CoreErrorMapper.fromDioException(exception);
    }
  }

  void dispose() => unawaited(_sessionLostController.close());
}
