import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:file/file.dart' show FileSystem;
import 'package:file/local.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' hide Notification;
import 'package:flutter_cache_manager/flutter_cache_manager.dart'
    hide FileSystem;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:riverpod/riverpod.dart';
import 'package:rxdart/rxdart.dart';

ProviderContainer? _globalProviderContainer;

ProviderContainer get globalProviderContainer =>
    _globalProviderContainer ??= ProviderContainer();

@visibleForTesting
set globalProviderContainer(ProviderContainer? value) =>
    _globalProviderContainer = value;

@visibleForTesting
void resetGlobalProviderContainer() {
  _globalProviderContainer?.dispose();
  _globalProviderContainer = null;
}

@visibleForTesting
void initGlobalProviderContainer(List<Override> overrides) {
  globalProviderContainer = ProviderContainer(overrides: overrides);
}

final deviceInfoServiceProvider = FutureProvider<DeviceInfoService>(
  (ref) async {
    final currentPlatformService = ref.read(currentPlatformServiceProvider);
    final deviceInfoPlugin = DeviceInfoPlugin();

    return DeviceInfoService(
      androidDeviceInfo: currentPlatformService.isAndroid
          ? await deviceInfoPlugin.androidInfo
          : null,
      iosDeviceInfo: currentPlatformService.isIOS
          ? await deviceInfoPlugin.iosInfo
          : null,
      webBrowserInfo: currentPlatformService.isWeb
          ? await deviceInfoPlugin.webBrowserInfo
          : null,
      linuxDeviceInfo: currentPlatformService.isLinux
          ? await deviceInfoPlugin.linuxInfo
          : null,
      macOSDeviceInfo: currentPlatformService.isMacOS
          ? await deviceInfoPlugin.macOsInfo
          : null,
      windowsDeviceInfo: currentPlatformService.isWindows
          ? await deviceInfoPlugin.windowsInfo
          : null,
    );
  },
);

final encryptionServiceProvider = Provider<EncryptionService>(
  (ref) => EncryptionService(),
);

final Provider<DatabaseService> databaseServiceProvider =
    Provider<DatabaseService>(
      (ref) => DatabaseService(ref.watch(graphQLClientProvider)),
    );

final graphQLClientProvider = Provider<DBGraphQLClient>(
  (ref) {
    final loggingService = ref.read(loggingServiceProvider);

    return DBGraphQLClient(
      defaultPolicies: DefaultPolicies(
        query: Policies(fetch: FetchPolicy.cacheAndNetwork),
        watchQuery: Policies(fetch: FetchPolicy.cacheAndNetwork),
        subscribe: Policies(fetch: FetchPolicy.cacheAndNetwork),
      ),
      link: Link.concat(
        loggingService.loggingLink,
        ref.watch(addAuthLinkProvider),
      ),
      cache: GraphQLCache(
        store: ref.watch(graphQLCacheStore),
        typePolicies: GqlTypePolicies.policies,
      ),
      connectivityStream: ref
          .watch(connectivityServiceProvider)
          .connectivityStream,
    );
  },
);

final addAuthLinkProvider = Provider<AddAuthLink>(
  (ref) => AddAuthLink(
    credentialsStream: ref
        .watch(authStorageProvider)
        .getAuthDataFromCache()
        .asStream()
        .concatWith([ref.watch(authRepositoryProvider).userChanges])
        .map(
          (user) => switch (user) {
            AuthUser(:final uid, :final hasuraUserId, :final idToken) =>
              AuthLinkCredentials(
                uid: uid,
                hasuraUserId: hasuraUserId,
                idToken: idToken,
              ),
            null => null,
          },
        ),
    url: ref.watch(secretsServiceProvider).hasuraServer,
  ),
);

final graphQLCacheStore = Provider<GqlKvStore>((ref) {
  final store = GqlKvStore(
    SyncKVStore.fromLoaded<Json>(GqlKvStore.storeName),
  );
  ref.read(userDataWiperProvider).register(store.reset);

  ref.onDispose(store.close);

  return store;
});

final connectivityPluginProvider = Provider<Connectivity>(
  (ref) => Connectivity(),
);

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService(
    connectivityPlugin: ref.watch(connectivityPluginProvider),
    dio: ref.watch(dioProvider),
    secretsService: ref.watch(secretsServiceProvider),
  );

  ref.onDispose(service.dispose);

  return service;
});

final secretsServiceProvider = Provider<SecretsService>(
  (ref) => const SecretsService(),
);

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

final loggingSettingsStoreProvider = Provider<LoggingSettingsStore>(
  (ref) => SharedPreferencesLoggingSettingsStore(),
);

final loggingServiceProvider = Provider<LoggingService>(
  (ref) {
    final loggingService = LoggingService(
      [
        SentryLoggingProvider(),
        PostHogLoggingProvider(ref.watch(postHogClientProvider)),
      ],
      ref.watch(loggingSettingsStoreProvider),
    );

    ref.onDispose(loggingService.dispose);

    return loggingService;
  },
);

final postHogClientProvider = Provider<PostHogClient>(
  (ref) => PostHogClient(Posthog()),
);

final analyticsServiceProvider = Provider<AnalyticsService>(
  (ref) => AnalyticsService(
    [PostHogAnalyticsProvider(ref.watch(postHogClientProvider))],
    ref.watch(loggingServiceProvider),
    isAnalyticsEnabled: () =>
        !kDebugMode && ref.read(featureFlagsRepoProvider).enableAnalytics,
  ),
);

final analyticsBlocObserverProvider = Provider<AnalyticsBlocObserver>(
  (ref) => AnalyticsBlocObserver(ref.watch(analyticsServiceProvider)),
);

final loggingBlocObserverProvider = Provider<LoggingBlocObserver>(
  (ref) => LoggingBlocObserver(ref.watch(loggingServiceProvider)),
);

final userPreferencesServiceProvider = Provider<UserPreferencesService>(
  (ref) => UserPreferencesService(
    box: SyncKVStore.fromLoaded(UserPreferencesService.storeName),
    databaseService: ref.watch(databaseServiceProvider),
    authBloc: ref.watch(authBlocProvider),
  ),
);

final firebaseAuthProvider = Provider((_) => FirebaseAuth.instance);
final firebaseDatabaseProvider = Provider((_) => FirebaseDatabase.instance);
final firebaseFunctionsProvider = Provider(
  (_) => FirebaseFunctions.instanceFor(region: 'europe-west6'),
);
final firebaseMessagingProvider = Provider((_) => FirebaseMessaging.instance);
final firebaseRemoteConfigProvider = Provider(
  (_) => FirebaseRemoteConfig.instance,
);

final featureFlagsRepoProvider = Provider<FeatureFlagsRepository>(
  (ref) => FeatureFlagsRepository(
    packageInfo: ref.read(packageInfoPluginProvider).requireValue,
    remoteConfig: ref.read(firebaseRemoteConfigProvider),
  ),
);

final dioProvider = Provider(
  (ref) {
    final dio = Dio();
    ref.onDispose(dio.close);

    final loggingService = ref.read(loggingServiceProvider);
    dio.interceptors.add(loggingService.dioInterceptor);

    return dio;
  },
);

final functionsServiceProvider = Provider<FunctionsService>(
  (ref) => FunctionsService(dio: ref.watch(dioProvider)),
);

final geocoderProvider = Provider<Geocoder>(
  (ref) => NominatimGeocoder(dio: ref.watch(dioProvider)),
);

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(
    aOptions: AndroidOptions(storageNamespace: 'secure_storage'),
    webOptions: WebOptions(
      dbName: 'secure_storage',
      publicKey: 'secure_storage_pub_key',
    ),
  ),
);

final localNotificationsPluginProvider =
    Provider<FlutterLocalNotificationsPlugin>(
      (ref) => FlutterLocalNotificationsPlugin(),
    );

final thisDevicePushRegistrationProvider = Provider<ThisDevicePushRegistration>(
  (ref) => ThisDevicePushRegistration(
    firebaseMessaging: ref.watch(firebaseMessagingProvider),
    functionsService: ref.watch(functionsServiceProvider),
  ),
);

final notificationsServiceProvider = Provider<NotificationsService>((ref) {
  final notificationsService = NotificationsService(
    localNotificationsPlugin: ref.watch(localNotificationsPluginProvider),
    firebaseMessaging: ref.watch(firebaseMessagingProvider),
    authRepository: ref.watch(authRepositoryProvider),
    analyticsService: ref.watch(analyticsServiceProvider),
    thisDevicePushRegistration: ref.watch(thisDevicePushRegistrationProvider),
    storage: ref.watch(notificationsStorageProvider),
    onForegroundMessageStream: FirebaseMessaging.onMessage,
    onMessageOpenedAppStream: FirebaseMessaging.onMessageOpenedApp,
  );

  ref.onDispose(notificationsService.dispose);

  return notificationsService;
});

final notificationsStorageProvider = Provider<NotificationsStorage>(
  (ref) => NotificationsStorageImpl(
    ref
        .read(sembastProvider(KvDatabase.shared))
        .requireValue
        .serializableKv(
          'Notifications',
          fromJson: Notification.fromJson,
          toJson: (n) => n.toJson(),
        ),
    userDataWiper: ref.read(userDataWiperProvider),
  ),
);

final notificationsSettingsProvider = Provider<NotificationsSettingsStorage>(
  (ref) => NotificationsSettingsStorage(
    SyncKVStore.fromLoaded<NotificationSetting>('NotificationsSettings'),
  ),
);

final localAuthServiceProvider = Provider<LocalAuthService>((ref) {
  final localAuthBloc = LocalAuthService(
    localAuthPlugin: ref.watch(localAuthPluginProvider),
    authRepository: ref.watch(authRepositoryProvider),
    notificationService: ref.watch(notificationsServiceProvider),
    userDataWiper: ref.watch(userDataWiperProvider),
  );

  ref.onDispose(localAuthBloc.dispose);

  return localAuthBloc;
});

final localAuthPluginProvider = Provider<LocalAuthentication>(
  (ref) => LocalAuthentication(),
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

final screenCaptureAttemptsRecorderProvider =
    Provider<ScreenCaptureAttemptsRecorder>(
      (ref) => ScreenCaptureAttemptsRecorder(
        attemptEventsStream: screenCaptureAttempts().mapNotNull(
          ScreenCaptureKind.byValueOrNull,
        ),
        authBloc: ref.watch(authBlocProvider),
        screenCaptureAttempts: ref
            .watch(databaseServiceProvider)
            .screenCaptureAttempts,
        logging: ref.watch(loggingServiceProvider),
      ),
    );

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

final viewableObjectServiceProvider = Provider<ViewableObjectService>(
  (ref) => kIsWeb
      ? throw Exception('Web version does not support viewing data')
      : ViewableObjectService(router: $appRouter.router),
);

final baseCacheManagerProvider = Provider<BaseCacheManager>((ref) {
  final cacheManager = CacheManager(
    Config(
      'cachedImages',
      maxNrOfCacheObjects: 500,
      stalePeriod: const Duration(days: 365),
    ),
  );

  ref.read(userDataWiperProvider).register(cacheManager.emptyCache);

  ref.onDispose(cacheManager.dispose);

  return cacheManager;
});

final imageUrlCacheServiceProvider = Provider<ImageUrlCacheService>(
  (ref) => ImageUrlCacheService(
    cacheManager: ref.watch(baseCacheManagerProvider),
    box: SyncKVStore.fromLoaded<String>(ImageUrlCacheService.storeName),
  ),
);

final launcherServiceProvider = Provider<LauncherService>(
  (ref) => LauncherService(),
);

final smsComposerApiProvider = Provider<SmsComposerApi>(
  (ref) => SmsComposerApi(),
);

final bulkActionsRegistryProvider = Provider<BulkActionsRegistry>(
  (ref) => BulkActionsRegistry.standard,
);

final locationParsingServiceProvider = Provider<LocationParsingService>(
  (ref) => const LocationParsingService(),
);

final packageInfoPluginProvider = FutureProvider<PackageInfo>(
  (ref) => PackageInfo.fromPlatform(),
);

final aboutAppServiceProvider = Provider<AboutAppService>(
  (ref) => AboutAppService(
    urlLauncher: ref.watch(launcherServiceProvider).launchUrl,
    version: ref.watch(packageInfoPluginProvider).requireValue.version,
    appIcon: Image.asset('assets/logo.png', width: 50, height: 50),
    privacyPolicyUrl: Uri.parse(
      'https://church-data-admin.firebaseapp.com/privacy-policy/',
    ),
    termsOfServiceUrl: Uri.parse(
      'https://church-data-admin.firebaseapp.com/terms-of-service/',
    ),
    githubUrl: Uri(
      scheme: 'https',
      host: 'github.com',
      path: 'Andrew-Bekhiet/church_admin',
    ),
  ),
);

final imagePickerServiceProvider = Provider<ImagePickerService>(
  (ref) => ImagePickerService(
    imagePicker: ref.watch(imagePickerPluginProvider),
    imageCropper: ref.watch(imageCropperPluginProvider),
    analyticsService: ref.watch(analyticsServiceProvider),
  ),
);

final imagePickerPluginProvider = Provider<ImagePicker>((ref) => ImagePicker());

final imageCropperPluginProvider = Provider<ImageCropper>(
  (ref) => ImageCropper(),
);

final contactsServiceProvider = Provider<ContactsService>(
  (ref) => const ContactsService(),
);

final phoneNumberServiceProvider = Provider<PhoneNumberService>(
  (ref) => const PhoneNumberService(),
);

final themingServiceProvider = Provider<ThemingService>(
  (ref) => ThemingService(
    userPreferencesService: ref.watch(userPreferencesServiceProvider),
  ),
);

final shareServiceProvider = Provider<ShareService>(
  (ref) => const ShareService(),
);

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
  ),
);

final Provider<UserDataWiper> userDataWiperProvider = Provider<UserDataWiper>(
  (ref) {
    final wiper =
        UserDataWiper(
            userChangesStream: ref.watch(authRepositoryProvider).userChanges,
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

final currentPlatformServiceProvider = Provider<CurrentPlatformService>(
  (ref) => const CurrentPlatformService(),
);

final homeDailyDataRepositoryProvider = Provider<HomeDailyDataRepository>(
  (ref) => HomeDailyDataRepository(
    advancedQueryParser: ref.watch(databaseServiceProvider).advancedQueryParser,
    currentIndexes: SyncKVStore.fromLoaded<Map>('HomeDailyDataIndexes'),
    versesData: kVersesData,
    // Chunks the sneksar data into a list of list of 30 strings or less
    // each corresponding to a day in the coptic calendar month
    sneksarData: kRawSneksarData.fold(
      [[]],
      (acc, c) => [
        ...acc.take(acc.length - 1),
        if (acc.last.length < 30)
          [...acc.last, c]
        else ...[
          acc.last,
          [c],
        ],
      ],
    ),
    sayingData: kSayings,
  ),
);

final homeCubitProvider = Provider<HomeCubit>(
  (ref) {
    final authBloc = ref.watch(authBlocProvider);
    final homeCubit = HomeCubit(
      userPreferencesService: ref.watch(userPreferencesServiceProvider),
      databaseService: ref.watch(databaseServiceProvider),
      homeDailyDataRepository: ref.watch(homeDailyDataRepositoryProvider),
      userDataStream: authBloc.userDataStream,
      authRepository: ref.watch(authRepositoryProvider),
      localAuthService: ref.watch(localAuthServiceProvider),
      userPersistenceService: ref.watch(userPersistenceServiceProvider),
      analyticsService: ref.watch(analyticsServiceProvider),
      notebookMarksLostAtSignOut: () =>
          ref.read(offlineMarksAtSignOutProvider).lostAtLastSignOut,
    );
    ref.onDispose(homeCubit.close);

    return homeCubit;
  },
);

final fileSystemProvider = Provider<FileSystem>(
  (ref) => const LocalFileSystem(),
);

final coreApiConfigProvider = Provider<CoreApiConfig>(
  (ref) => CoreApiConfig.fromEnvironment(),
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
  (ref) => AnswerDraftStore(),
);

final offlineMarkQueueProvider = Provider<OfflineMarkQueue>(
  (ref) => OfflineMarkQueue(),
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
