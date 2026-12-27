import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/repos/logging_settings_store.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/repos/sync_kv_store.dart';
import 'package:church_admin/src/core/services/about_app_service.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/services/device_info_service.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/core/services/launcher_service.dart';
import 'package:church_admin/src/core/services/phone_number_service.dart';
import 'package:church_admin/src/core/services/post_hog_client.dart';
import 'package:church_admin/src/core/services/router/app_router.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/core/services/screen_capture_attempts_api.g.dart'
    show screenCaptureAttempts;
import 'package:church_admin/src/core/services/secrets/secrets_service.dart';
import 'package:church_admin/src/core/services/share_service.dart';
import 'package:church_admin/src/core/services/sms_composer_api.g.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/utils/to_coptic_date.dart';
import 'package:church_admin/src/features/analytics/application/services/analytics_bloc_observer.dart';
import 'package:church_admin/src/features/analytics/data/repos/post_hog_analytics_provider.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/bulk_actions_registry.dart';
import 'package:church_admin/src/features/contacts/application/contacts_service.dart';
import 'package:church_admin/src/features/entity_kit/application/image_picker_service.dart';
import 'package:church_admin/src/features/entity_kit/application/image_url_cache_service.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/data/home_daily_data_repository.dart';
import 'package:church_admin/src/features/home/data/sayings.dart';
import 'package:church_admin/src/features/home/data/sneksar.dart';
import 'package:church_admin/src/features/home/data/verses.dart';
import 'package:church_admin/src/features/logging/application/services/logging_bloc_observer.dart';
import 'package:church_admin/src/features/logging/data/repos/post_hog_logging_provider.dart';
import 'package:church_admin/src/features/logging/data/repos/sentry_logging_provider.dart';
import 'package:church_admin/src/features/logging/data/repos/shared_preferences_logging_settings_store.dart';
import 'package:church_admin/src/features/places/application/geocoding/geocoder.dart';
import 'package:church_admin/src/features/places/application/geocoding/nominatim_geocoder.dart';
import 'package:church_admin/src/features/places/application/location_parsing_service.dart';
import 'package:church_admin/src/features/screen_capture/application/screen_capture_attempts_recorder.dart';
import 'package:church_admin/src/features/screen_capture/domain/models/screen_capture_kind.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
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
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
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

final connectivityPluginProvider = Provider<Connectivity>(
  (_) => Connectivity(),
);

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService(
    connectivityPlugin: ref.watch(connectivityPluginProvider),
    dio: ref.watch(dioProvider),
    secretsService: ref.watch(secretsServiceProvider),
    loggingService: ref.watch(loggingServiceProvider),
  );

  ref.onDispose(service.dispose);

  return service;
});

final secretsServiceProvider = Provider<SecretsService>(
  (_) => const SecretsService(),
);

final loggingSettingsStoreProvider = Provider<LoggingSettingsStore>(
  (_) => SharedPreferencesLoggingSettingsStore(),
);

final loggingServiceProvider = Provider<LoggingService>(
  (ref) {
    final loggingService = LoggingService(
      [
        SentryLoggingProvider(
          secretsService: ref.watch(secretsServiceProvider),
        ),
        PostHogLoggingProvider(
          ref.watch(postHogClientProvider),
          secretsService: ref.watch(secretsServiceProvider),
        ),
      ],
      ref.watch(loggingSettingsStoreProvider),
    );

    ref.onDispose(loggingService.dispose);

    return loggingService;
  },
);

final postHogClientProvider = Provider<PostHogClient>(
  (_) => PostHogClient(Posthog()),
);

final analyticsServiceProvider = Provider<AnalyticsService>(
  (ref) => AnalyticsService(
    [
      PostHogAnalyticsProvider(
        ref.watch(postHogClientProvider),
        secretsService: ref.watch(secretsServiceProvider),
      ),
    ],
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
    loggingService: ref.watch(loggingServiceProvider),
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
  (ref) => FunctionsService(
    dio: ref.watch(dioProvider),
    secretsService: ref.watch(secretsServiceProvider),
    firebaseFunctions: ref.watch(firebaseFunctionsProvider),
  ),
);

final geocoderProvider = Provider<Geocoder>(
  (ref) => NominatimGeocoder(dio: ref.watch(dioProvider)),
);

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (_) => const FlutterSecureStorage(
    aOptions: AndroidOptions(storageNamespace: 'secure_storage'),
    webOptions: WebOptions(
      dbName: 'secure_storage',
      publicKey: 'secure_storage_pub_key',
    ),
  ),
);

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

final viewableObjectServiceProvider = Provider<ViewableObjectService>(
  (_) => kIsWeb
      ? throw Exception('Web version does not support viewing data')
      : ViewableObjectService(router: $appRouter.router),
);

final baseCacheManagerProvider = Provider<BaseCacheManager>((ref) {
  const maxCachedImages = 500;
  final cacheManager = CacheManager(
    Config(
      'cachedImages',
      maxNrOfCacheObjects: maxCachedImages,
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
    functionsService: ref.watch(functionsServiceProvider),
    box: SyncKVStore.fromLoaded<String>(ImageUrlCacheService.storeName),
  ),
);

final launcherServiceProvider = Provider<LauncherService>(
  (_) => LauncherService(),
);

final smsComposerApiProvider = Provider<SmsComposerApi>(
  (_) => SmsComposerApi(),
);

final bulkActionsRegistryProvider = Provider<BulkActionsRegistry>(
  (_) => BulkActionsRegistry.standard,
);

final locationParsingServiceProvider = Provider<LocationParsingService>(
  (ref) => LocationParsingService(
    dio: ref.watch(dioProvider),
    geocoder: ref.watch(geocoderProvider),
  ),
);

final packageInfoPluginProvider = FutureProvider<PackageInfo>(
  (_) => PackageInfo.fromPlatform(),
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

final imagePickerPluginProvider = Provider<ImagePicker>((_) => ImagePicker());

final imageCropperPluginProvider = Provider<ImageCropper>(
  (_) => ImageCropper(),
);

final contactsServiceProvider = Provider<ContactsService>(
  (_) => const ContactsService(),
);

final phoneNumberServiceProvider = Provider<PhoneNumberService>(
  (_) => const PhoneNumberService(),
);

final themingServiceProvider = Provider<ThemingService>(
  (ref) => ThemingService(
    userPreferencesService: ref.watch(userPreferencesServiceProvider),
  ),
);

final shareServiceProvider = Provider<ShareService>(
  (_) => const ShareService(),
);

final currentPlatformServiceProvider = Provider<CurrentPlatformService>(
  (_) => const CurrentPlatformService(),
);

final homeDailyDataRepositoryProvider = Provider<HomeDailyDataRepository>(
  (ref) => HomeDailyDataRepository(
    advancedQueryParser: ref.watch(databaseServiceProvider).advancedQueryParser,
    currentIndexes: SyncKVStore.fromLoaded<Map<dynamic, dynamic>>(
      'HomeDailyDataIndexes',
    ),
    versesData: kVersesData,
    // Chunks the sneksar data into a list of list of 30 strings or less
    // each corresponding to a day in the coptic calendar month
    sneksarData: kRawSneksarData.fold(
      [[]],
      (acc, c) => [
        ...acc.take(acc.length - 1),
        if (acc.last.length < ToCopticDate.daysInCopticMonth)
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
  (_) => const LocalFileSystem(),
);
