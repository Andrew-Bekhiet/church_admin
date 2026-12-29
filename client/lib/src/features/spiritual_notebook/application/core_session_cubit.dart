import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_session_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_manager.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_session_tokens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CoreSessionCubit extends Cubit<CoreSessionState> {
  static CoreSessionCubit get I =>
      globalProviderContainer.read(coreSessionCubitProvider);

  final CoreSessionManager _sessionManager;
  late final StreamSubscription<CoreApiException> _sessionLostSubscription;
  late final StreamSubscription<bool> _reconnectSubscription;
  Timer? _rateLimitWait;
  int _generation = 0;

  // Whether the Core asked to wait before it is asked again; the cubit asks
  // again by itself once the wait is over.
  bool get _isWaitingOutRateLimit => _rateLimitWait?.isActive ?? false;

  CoreSessionCubit({
    required this._sessionManager,
    required Stream<bool> connectivity,
  }) : super(const CoreSessionInitial()) {
    _sessionLostSubscription = _sessionManager.sessionLost.listen(
      (exception) => emit(_stateAfter(exception)),
    );
    _reconnectSubscription = connectivity
        .distinct()
        .skip(1)
        .where((isConnected) => isConnected)
        .listen((_) => unawaited(ensureSessionAfterOutage()));
  }

  /// Starts the session unless it is up or loading, or the Core asked to
  /// wait.
  Future<void> ensureSession() async {
    if (state is CoreSessionReady ||
        state is CoreSessionLoading ||
        _isWaitingOutRateLimit) {
      return;
    }

    await _startSession(
      () async =>
          await _sessionManager.restoreOrEndStoredSession() ??
          await _sessionManager.exchange(),
    );
  }

  /// Asks the Core again once it may be within reach: the network came back,
  /// or the servant came back to the app. Only a session the Core was out of
  /// reach for is asked again, and not while the Core asked to wait. The
  /// home's quiet gates offer no retry of their own.
  Future<void> ensureSessionAfterOutage() async {
    if (state is! CoreSessionUnavailable ||
        (_rateLimitWait?.isActive ?? false)) {
      return;
    }

    await ensureSession();
  }

  /// Asks the Core for a new session with a fresh Firebase ID token, from the
  /// state the gate shows after a failure. Does nothing while a session is
  /// loading, or while the Core asked to wait, after which the cubit tries
  /// again by itself.
  Future<void> retry() async {
    if (state is CoreSessionLoading || _isWaitingOutRateLimit) return;

    await _startSession(() => _sessionManager.exchange(forceRefresh: true));
  }

  void reset() {
    _generation++;
    _rateLimitWait?.cancel();
    if (isClosed) return;
    emit(const CoreSessionInitial());
  }

  Future<void> _startSession(
    Future<CoreSessionTokens> Function() session,
  ) async {
    final generation = _generation;
    emit(const CoreSessionLoading());
    try {
      final tokens = await session();
      if (_isStale(generation)) return;
      _rateLimitWait?.cancel();
      emit(CoreSessionReady(tokens: tokens));
    } on CoreApiException catch (exception) {
      if (_isStale(generation)) return;
      emit(_stateAfter(exception));
      if (exception case CoreRateLimitedException(:final retryAfterSeconds)) {
        _rateLimitWait?.cancel();
        _rateLimitWait = Timer(
          Duration(seconds: retryAfterSeconds),
          () => unawaited(_startSession(session)),
        );
      }
    }
  }

  bool _isStale(int generation) => isClosed || generation != _generation;

  CoreSessionState _stateAfter(CoreApiException exception) =>
      switch (exception) {
        CoreUserNotProvisionedException() => const CoreSessionNotProvisioned(),
        CoreUnauthenticatedException() ||
        CoreTokenExpiredException() => const CoreSessionSignedOut(),
        _ => CoreSessionUnavailable(error: exception),
      };

  @override
  Future<void> close() {
    _rateLimitWait?.cancel();
    unawaited(_sessionLostSubscription.cancel());
    unawaited(_reconnectSubscription.cancel());

    return super.close();
  }
}
