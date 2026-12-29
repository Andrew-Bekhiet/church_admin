import 'dart:async';
import 'dart:io' show HttpStatus;

import 'package:church_admin/src/features/spiritual_notebook/data/core_error_mapper.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_storage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_token_grant.dart';
import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:uuid/uuid.dart';

/// Gets, keeps and ends the user's Core session. Every failure, the Firebase
/// ID token and the Keychain or Keystore included, reaches the caller as a
/// [CoreApiException].
class CoreSessionManager {
  static const Duration _proactiveRefreshWindow = Duration(seconds: 60);
  static const Duration _signOutTimeout = Duration(seconds: 10);
  static const String _firebaseNetworkFailure = 'network-request-failed';

  // The 4xx answers that mean "not now" rather than "never": a timeout and
  // a rate limit.
  static const Set<int> _retryableClientErrorStatuses = {
    HttpStatus.requestTimeout,
    HttpStatus.tooManyRequests,
  };

  final Dio _dio;
  final CoreApiConfig _config;
  final CoreSessionStorage _storage;
  final Future<String?> Function({required bool forceRefresh}) _fetchIdToken;
  final String? Function() _currentFirebaseUid;
  final Uuid _uuid;
  final StreamController<CoreApiException> _sessionLostController =
      StreamController.broadcast();

  CoreSessionTokens? _cachedTokens;

  // The exchange or refresh under way: one at a time, so a second tap does
  // not start a second session and the single-use refresh token goes once.
  Future<CoreSessionTokens>? _inFlightRenewal;
  int _sessionEpoch = 0;

  Stream<CoreApiException> get sessionLost => _sessionLostController.stream;

  CoreSessionManager({
    required this._dio,
    required this._config,
    required this._storage,
    required this._fetchIdToken,
    required this._currentFirebaseUid,
    this._uuid = const Uuid(),
  });

  /// The stored session, when it is the signed-in Firebase user's. A session
  /// another user left is not restored: it is deleted from the device and
  /// ended on the Core.
  Future<CoreSessionTokens?> restoreOrEndStoredSession() async {
    final epoch = _sessionEpoch;
    final stored = await _offTheCore(_storage.read);
    if (epoch != _sessionEpoch || stored == null) return null;

    final currentUid = _currentFirebaseUid();
    if (currentUid == null) return null;
    if (!stored.isIssuedTo(currentUid)) {
      await _offTheCore(_storage.clear);
      unawaited(_tryEndServerSession(stored));

      return null;
    }

    _cachedTokens = stored;

    return stored;
  }

  /// A new session for the signed-in Firebase user; a call while an exchange
  /// or refresh is under way joins it.
  Future<CoreSessionTokens> exchange({bool forceRefresh = false}) =>
      _runSingleFlight(() => _exchange(forceRefresh: forceRefresh));

  Future<String> validAccessToken() async {
    final existing =
        _cachedTokensOfCurrentUser() ?? await restoreOrEndStoredSession();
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
    final tokens = _cachedTokens ?? await _offTheCore(_storage.read);
    _cachedTokens = null;
    await _offTheCore(_storage.clear);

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

  Future<CoreSessionTokens> _exchange({required bool forceRefresh}) async {
    if (!_config.isConfigured) {
      throw const CoreNetworkException(
        message: 'CORE_API_BASE_URL is not configured',
      );
    }

    final epoch = _sessionEpoch;
    final firebaseUid = _currentFirebaseUid();
    final idToken = await _offTheCore(
      () => _fetchIdToken(forceRefresh: forceRefresh),
    );
    if (firebaseUid == null || idToken == null || idToken.isEmpty) {
      throw const CoreUnauthenticatedException(
        message: 'No signed-in Firebase user',
      );
    }

    final response = await _post<Map<String, dynamic>>(
      '/v1/auth/exchange',
      data: {'id_token': idToken, 'client_app': _config.clientApp},
    );
    final tokens = _tokensFrom(response.data, firebaseUid: firebaseUid);
    await _store(tokens, epoch: epoch);

    return tokens;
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
      if (_mayRefreshLater(exception)) rethrow;

      return _exchangeOrReportLostSession(forceRefresh: true);
    }
  }

  // Whether the same refresh may still work later: the Core was out of
  // reach, failed, timed out or asked to wait. A refresh token it refused
  // with any other 4xx never works again, whatever code came with it.
  bool _mayRefreshLater(CoreApiException exception) => switch (exception) {
    CoreServerException(:final statusCode?)
        when statusCode >= HttpStatus.badRequest &&
            statusCode < HttpStatus.internalServerError =>
      _retryableClientErrorStatuses.contains(statusCode),
    _ => exception.isTransient,
  };

  Future<CoreSessionTokens> _exchangeOrReportLostSession({
    required bool forceRefresh,
  }) async {
    final epoch = _sessionEpoch;
    try {
      return await _exchange(forceRefresh: forceRefresh);
    } on CoreApiException catch (exception) {
      if (epoch != _sessionEpoch) rethrow;

      _cachedTokens = null;
      await _offTheCore(_storage.clear);
      if (!exception.isTransient) _sessionLostController.add(exception);
      rethrow;
    }
  }

  Future<CoreSessionTokens> _refresh(CoreSessionTokens tokens) async {
    final response = await _post<Map<String, dynamic>>(
      '/v1/auth/refresh',
      data: {'refresh_token': tokens.refreshToken},
    );

    return _tokensFrom(response.data, firebaseUid: tokens.firebaseUid);
  }

  // The session the Core answered. An answer this app cannot read fails as
  // unexpected, like every other failure, so the gate offers its retry.
  CoreSessionTokens _tokensFrom(
    Map<String, dynamic>? answer, {
    required String firebaseUid,
  }) {
    try {
      return CoreTokenGrant.fromJson(
        answer ?? const {},
      ).sessionFor(firebaseUid, now: clock.now().toUtc());
    } on Object catch (error) {
      throw CoreServerException.unexpected(error);
    }
  }

  Future<void> _store(CoreSessionTokens tokens, {required int epoch}) async {
    if (epoch != _sessionEpoch) {
      throw const CoreUnauthenticatedException(
        message: 'Session signed out while it was being renewed',
      );
    }

    _cachedTokens = tokens;
    await _offTheCore(() => _storage.write(tokens));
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

  // Runs [step], which works outside the Core (the Firebase ID token, the
  // Keychain or Keystore), and turns its failure into what it means for the
  // session: offline, signed out, or any other failure.
  Future<T> _offTheCore<T>(Future<T> Function() step) async {
    try {
      return await step();
    } on FirebaseAuthException catch (exception) {
      final message = exception.message ?? exception.code;

      throw exception.code == _firebaseNetworkFailure
          ? CoreNetworkException(message: message)
          : CoreUnauthenticatedException(message: message);
    } on Object catch (error) {
      throw CoreServerException.unexpected(error);
    }
  }

  void dispose() => unawaited(_sessionLostController.close());
}
