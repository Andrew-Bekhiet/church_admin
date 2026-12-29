import 'dart:async';

import 'package:church_admin/src/core/controllers/router_refresh_stream.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/repos/sync_kv_store.dart';
import 'package:church_admin/src/core/services/user_persistence_service.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_repository.dart';
import 'package:church_admin/src/features/auth/data/repos/auth_storage.dart';
import 'package:church_admin/src/features/auth/data/repos/firebase_auth_repository.dart';
import 'package:church_admin/src/features/auth/data/repos/user_data_wiper.dart';
import 'package:church_admin/src/features/local_auth/application/local_auth_service.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_manager.dart';
import 'package:local_auth/local_auth.dart';
import 'package:riverpod/riverpod.dart';
import 'package:rxdart/rxdart.dart';

final authBlocProvider = Provider<AuthBloc>((ref) {
  final authBloc = AuthBloc(
    authRepository: ref.watch(authRepositoryProvider),
    authStorage: ref.watch(authStorageProvider),
    databaseService: ref.watch(databaseServiceProvider),
    connectivityStream: ref
        .watch(connectivityServiceProvider)
        .connectivityStream,
    functionsService: ref.watch(functionsServiceProvider),
    featureFlagsRepository: ref.watch(featureFlagsRepoProvider),
    analyticsService: ref.watch(analyticsServiceProvider),
    loggingService: ref.watch(loggingServiceProvider),
  );

  ref.onDispose(authBloc.close);

  return authBloc;
});

final localAuthServiceProvider = Provider<LocalAuthService>((ref) {
  final localAuthBloc = LocalAuthService(
    localAuthPlugin: ref.watch(localAuthPluginProvider),
    authRepository: ref.watch(authRepositoryProvider),
    notificationService: ref.watch(notificationsServiceProvider),
    userDataWiper: ref.watch(userDataWiperProvider),
    loggingService: ref.watch(loggingServiceProvider),
    currentPlatformService: ref.watch(currentPlatformServiceProvider),
  );

  ref.onDispose(localAuthBloc.dispose);

  return localAuthBloc;
});

final localAuthPluginProvider = Provider<LocalAuthentication>(
  (_) => LocalAuthentication(),
);

final userPersistenceServiceProvider = Provider<UserPersistenceService>((ref) {
  final userPersistenceService = UserPersistenceService(
    auth: ref.watch(authBlocProvider),
    connectivityService: ref.watch(connectivityServiceProvider),
    firebaseDatabase: ref.watch(firebaseDatabaseProvider),
  );

  ref.onDispose(userPersistenceService.dispose);

  return userPersistenceService;
});

final routerRefreshStreamProvider = Provider<RouterRefreshStream>((ref) {
  final authBloc = ref.watch(authBlocProvider);

  final routerRefreshStream = RouterRefreshStream(
    Rx.combineLatest3(
      authBloc.stream.startWith(authBloc.state),
      ref.watch(localAuthServiceProvider).refreshUIStream.startWith(null),
      ref.watch(featureFlagsRepoProvider).onConfigChanged.startWith(null),
      //Just notify when any stream emits
      (_, _, _) => Object(),
    ),
  );

  ref.onDispose(routerRefreshStream.dispose);

  return routerRefreshStream;
});

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) {
    final firebaseAuthRepository = FirebaseAuthRepository(
      auth: ref.watch(firebaseAuthProvider),
      // Read at sign-out, not watched: the notebook's Core client registers
      // with the user data wiper, which watches this repository.
      beforeSignOut: () =>
          ref.read(offlineMarksAtSignOutProvider).sendThenForget(),
    );
    ref.onDispose(firebaseAuthRepository.dispose);

    return firebaseAuthRepository;
  },
);

final authStorageProvider = Provider<AuthStorage>(
  (ref) => AuthStorage(
    secureStorage: ref.watch(secureStorageProvider),
    userDataWiper: ref.watch(userDataWiperProvider),
    encryptionService: ref.watch(encryptionServiceProvider),
    loggingService: ref.watch(loggingServiceProvider),
  ),
);

final Provider<UserDataWiper> userDataWiperProvider = Provider<UserDataWiper>(
  (ref) {
    final wiper =
        UserDataWiper(
            userChangesStream: ref.watch(authRepositoryProvider).userChanges,
            loggingService: ref.watch(loggingServiceProvider),
          )
          ..register(SyncKVStore.clearAllLoaded)
          ..register(
            () => unawaited(
              ref
                  .read(coreSessionManagerProvider)
                  .signOut()
                  .catchError(
                    (Object error, StackTrace stackTrace) => ref
                        .read(loggingServiceProvider)
                        .exception(
                          LogRecord(
                            moduleName: '$CoreSessionManager',
                            error: error,
                            stackTrace: stackTrace,
                          ),
                        ),
                  ),
            ),
          )
          ..register(
            () => unawaited(ref.read(offlineMarkQueueProvider).clear()),
          )
          ..register(
            () => unawaited(ref.read(answerDraftStoreProvider).clear()),
          );

    ref.onDispose(wiper.dispose);

    return wiper;
  },
);
