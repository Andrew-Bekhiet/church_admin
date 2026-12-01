import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CoreSessionCubit extends Cubit<CoreSessionState> {
  static CoreSessionCubit get I =>
      globalProviderContainer.read(coreSessionCubitProvider);

  final CoreSessionManager _sessionManager;
  final OfflineMarkQueue _offlineMarkQueue;

  CoreSessionCubit({
    required CoreSessionManager sessionManager,
    required OfflineMarkQueue offlineMarkQueue,
  }) : _sessionManager = sessionManager,
       _offlineMarkQueue = offlineMarkQueue,
       super(const CoreSessionInitial());

  Future<void> ensureSession() async {
    if (state is CoreSessionReady || state is CoreSessionLoading) return;

    emit(const CoreSessionLoading());
    final stored = await _sessionManager.restore();
    if (isClosed) return;

    if (stored != null) {
      emit(CoreSessionReady(tokens: stored));

      return;
    }

    await signedIn();
  }

  Future<void> signedIn({bool forceRefresh = false}) async {
    emit(const CoreSessionLoading());
    try {
      final tokens = await _sessionManager.exchange(forceRefresh: forceRefresh);
      if (isClosed) return;
      emit(CoreSessionReady(tokens: tokens));
    } on CoreUserNotProvisionedException {
      if (isClosed) return;
      emit(const CoreSessionNotProvisioned());
    } on CoreUnauthenticatedException {
      if (isClosed) return;
      emit(const CoreSessionSignedOut());
    } on CoreApiException catch (exception) {
      if (isClosed) return;
      emit(CoreSessionUnavailable(message: exception.message));
    }
  }

  Future<void> signOut() async {
    await _sessionManager.signOut();
    await _offlineMarkQueue.clear();
    if (isClosed) return;
    emit(const CoreSessionSignedOut());
  }
}
