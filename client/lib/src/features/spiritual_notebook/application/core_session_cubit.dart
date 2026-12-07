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
  Timer? _rateLimitWait;
  int _generation = 0;

  CoreSessionCubit({
    required this._sessionManager,
    required this._notebookApi,
    required this._offlineMarkQueue,
  }) : super(const CoreSessionInitial()) {
    _sessionLostSubscription = _sessionManager.sessionLost.listen(
      (exception) => emit(_stateAfter(exception)),
    );
  }

  Future<void> ensureSession() async {
    if (state is CoreSessionReady || state is CoreSessionLoading) return;

    final generation = _generation;
    emit(const CoreSessionLoading());
    final stored = await _sessionManager.restore();
    if (_isStale(generation)) return;

    if (stored != null) {
      emit(CoreSessionReady(tokens: stored));

      return;
    }

    await _exchange(forceRefresh: false);
  }

  Future<void> signedIn({bool forceRefresh = false}) async {
    if (_rateLimitWait?.isActive ?? false) return;

    await _exchange(forceRefresh: forceRefresh);
  }

  /// Sends the marks queued offline while the Core session still holds, then
  /// forgets the rest; call it before the Firebase sign-out ends the session.
  /// Returns how many marks were lost.
  Future<int> sendQueuedMarksBeforeSignOut() async {
    try {
      return await _offlineMarkQueue
          .sendQueuedMarksThenClear(_notebookApi.sendQueuedMark)
          .timeout(_queuedMarksTimeout);
    } on TimeoutException {
      final unsent = await _offlineMarkQueue.readAll();
      await _offlineMarkQueue.clear();

      return unsent.length;
    }
  }

  void reset() {
    _generation++;
    _rateLimitWait?.cancel();
    if (isClosed) return;
    emit(const CoreSessionInitial());
  }

  Future<void> _exchange({required bool forceRefresh}) async {
    final generation = _generation;
    emit(const CoreSessionLoading());
    try {
      final tokens = await _sessionManager.exchange(forceRefresh: forceRefresh);
      if (_isStale(generation)) return;
      emit(CoreSessionReady(tokens: tokens));
    } on CoreApiException catch (exception) {
      if (_isStale(generation)) return;
      emit(_stateAfter(exception));
      if (exception case CoreRateLimitedException(:final retryAfterSeconds)) {
        _rateLimitWait = Timer(
          Duration(seconds: retryAfterSeconds),
          () => unawaited(_exchange(forceRefresh: forceRefresh)),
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
        _ => CoreSessionUnavailable(message: exception.userMessage),
      };

  @override
  Future<void> close() {
    _rateLimitWait?.cancel();
    unawaited(_sessionLostSubscription.cancel());

    return super.close();
  }
}
