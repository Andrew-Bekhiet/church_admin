import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CoreSessionCubit extends Cubit<CoreSessionState> {
  static CoreSessionCubit get I =>
      globalProviderContainer.read(coreSessionCubitProvider);

  static const Duration _queuedMarksTimeout = Duration(seconds: 10);

  final CoreSessionManager _sessionManager;
  final CoreNotebookApi _notebookApi;
  final OfflineMarkQueue _offlineMarkQueue;
  late final StreamSubscription<CoreApiException> _sessionLostSubscription;
  late final StreamSubscription<bool> _reconnectSubscription;
  Timer? _rateLimitWait;
  int _generation = 0;

  /// Whether the Core asked to wait before it is asked again; the cubit asks
  /// again by itself once the wait is over.
  bool get _isWaitingOutRateLimit => _rateLimitWait?.isActive ?? false;

  CoreSessionCubit({
    required this._sessionManager,
    required this._notebookApi,
    required this._offlineMarkQueue,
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

  /// Sends the marks queued offline while the Core session still holds, then
  /// forgets the rest; call it before the Firebase sign-out ends the session.
  /// Returns how many marks were lost. A send that takes too long or breaks
  /// loses what is left instead of holding up or failing the sign-out.
  Future<int> sendQueuedMarksBeforeSignOut() async {
    try {
      return await _offlineMarkQueue
          .sendQueuedMarksThenClear(_notebookApi.sendQueuedMark)
          .timeout(_queuedMarksTimeout);
    } on TimeoutException {
      return _forgetQueuedMarks();
    } on Object catch (error, stackTrace) {
      unawaited(
        LoggingService.I.exception(
          LogRecord(error: error, stackTrace: stackTrace),
        ),
      );

      return _forgetQueuedMarks();
    }
  }

  /// Forgets the marks still queued; returns how many there were.
  Future<int> _forgetQueuedMarks() async {
    final unsent = await _offlineMarkQueue.readAll();
    await _offlineMarkQueue.clear();

    return unsent.length;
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
