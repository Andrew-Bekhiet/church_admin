import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_session_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/answer_draft_store.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_auth_interceptor.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_dio.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_logging_interceptor.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_manager.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_storage.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_mark_queue.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_marks_at_sign_out.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:riverpod/riverpod.dart';

final coreApiConfigProvider = Provider<CoreApiConfig>(
  (_) => CoreApiConfig.fromEnvironment(),
);

final coreSessionStorageProvider = Provider<CoreSessionStorage>(
  (ref) => CoreSessionStorage(storage: ref.watch(secureStorageProvider)),
);

final coreSessionManagerProvider = Provider<CoreSessionManager>(
  (ref) {
    final firebaseAuth = ref.watch(firebaseAuthProvider);
    final dio = CoreDio.create();
    ref.onDispose(dio.close);
    dio.interceptors.add(
      CoreLoggingInterceptor(loggingService: ref.read(loggingServiceProvider)),
    );
    final manager = CoreSessionManager(
      dio: dio,
      config: ref.watch(coreApiConfigProvider),
      storage: ref.watch(coreSessionStorageProvider),
      fetchIdToken: ({required forceRefresh}) async =>
          firebaseAuth.currentUser?.getIdToken(forceRefresh),
      currentFirebaseUid: () => firebaseAuth.currentUser?.uid,
    );
    ref.onDispose(manager.dispose);

    return manager;
  },
);

final coreHttpClientProvider = Provider<CoreHttpClient>(
  (ref) {
    final version = ref.read(packageInfoPluginProvider).requireValue.version;
    final dio = CoreDio.create();
    ref.onDispose(dio.close);
    dio.interceptors.addAll([
      CoreAuthInterceptor(
        dio: dio,
        sessionManager: ref.watch(coreSessionManagerProvider),
        appVersion: version.split('+').first,
      ),
      CoreLoggingInterceptor(loggingService: ref.read(loggingServiceProvider)),
    ]);

    final client = CoreHttpClient(
      dio: dio,
      config: ref.watch(coreApiConfigProvider),
    );
    ref.onDispose(client.dispose);

    return client;
  },
);

final coreNotebookApiProvider = Provider<CoreNotebookApi>(
  (ref) {
    final api = CoreNotebookApi(http: ref.watch(coreHttpClientProvider));
    ref.read(userDataWiperProvider).register(api.clearCache);

    return api;
  },
);

final coreSupervisionApiProvider = Provider<CoreSupervisionApi>(
  (ref) => CoreSupervisionApi(http: ref.watch(coreHttpClientProvider)),
);

final coreGroupRulesApiProvider = Provider<CoreGroupRulesApi>(
  (ref) => CoreGroupRulesApi(http: ref.watch(coreHttpClientProvider)),
);

final coreQuestionsApiProvider = Provider<CoreQuestionsApi>(
  (ref) => CoreQuestionsApi(http: ref.watch(coreHttpClientProvider)),
);

final answerDraftStoreProvider = Provider<AnswerDraftStore>(
  (_) => AnswerDraftStore(loggingService: LoggingService.I),
);

final offlineMarkQueueProvider = Provider<OfflineMarkQueue>(
  (_) => OfflineMarkQueue(),
);

final offlineMarksAtSignOutProvider = Provider<OfflineMarksAtSignOut>(
  (ref) => OfflineMarksAtSignOut(
    offlineMarkQueue: ref.watch(offlineMarkQueueProvider),
    notebookApi: ref.watch(coreNotebookApiProvider),
    loggingService: ref.watch(loggingServiceProvider),
  ),
);

final coreSessionCubitProvider = Provider<CoreSessionCubit>(
  (ref) {
    final cubit = CoreSessionCubit(
      sessionManager: ref.watch(coreSessionManagerProvider),
      connectivity: ref.watch(connectivityServiceProvider).connectivityStream,
    );
    ref.read(userDataWiperProvider).register(cubit.reset);
    ref.onDispose(cubit.close);

    return cubit;
  },
);

final personDirectoryResolverProvider = Provider<PersonDirectoryResolver>(
  (ref) {
    final resolver = PersonDirectoryResolver(
      databaseService: ref.watch(databaseServiceProvider),
    );
    ref.read(userDataWiperProvider).register(resolver.clear);

    return resolver;
  },
);

final spiritualNotebookBootstrapCubitProvider =
    Provider<SpiritualNotebookBootstrapCubit>(
      (ref) {
        final cubit = SpiritualNotebookBootstrapCubit(
          notebookApi: ref.watch(coreNotebookApiProvider),
          supervisionApi: ref.watch(coreSupervisionApiProvider),
          forbiddenResponses: ref
              .watch(coreHttpClientProvider)
              .forbiddenResponses,
          currentRole: () =>
              CoreUserRole.of(ref.read(authBlocProvider).currentUserData),
        );
        ref.read(userDataWiperProvider).register(cubit.reset);
        ref.onDispose(cubit.close);

        return cubit;
      },
    );
