import 'dart:async';
import 'dart:ui';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/models/platform_value.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/features/initialization/application/initialization_service.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:church_admin/src/features/notifications/data/repos/notifications_settings_storage.dart';
import 'package:church_admin/src/features/notifications/data/repos/notifications_storage.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/fake_signed_in_auth_repository.dart';
import '../../../fakes/recording_analytics_provider.dart';
import '../application/notifications_service_test.mocks.dart';

abstract final class NotificationsServiceFixture {
  static const twoDaysInMilliseconds = 172800000;

  static Future<void> setUp() async {
    await setUpPermissionHandler();

    final overrides = [
      setUpInitializationService(),
      await setUpFirebaseMessaging(),
      setUpLocalNotificationsPlugin(),
      setUpAuthBloc(),
      setUpDatabaseService(),
      setUpFunctionsService(),
      setUpStorage(),
      setUpNotificationsService(),
      setUpNotificationsSettingsStorage(),
      setUpCacheManager(),
      setUpCurrentPlatformService(),
    ];

    initGlobalProviderContainer(overrides);
  }

  static NotificationsService createNewUnit() {
    return NotificationsService(
      authRepository: FakeSignedInAuthRepository(isSignedIn: true),
      analyticsService: AnalyticsService(
        [RecordingAnalyticsProvider()],
        FakeLoggingService(),
      ),
      thisDevicePushRegistration: globalProviderContainer.read(
        thisDevicePushRegistrationProvider,
      ),
      localNotificationsPlugin: globalProviderContainer.read(
        localNotificationsPluginProvider,
      ),
      firebaseMessaging: globalProviderContainer.read(
        firebaseMessagingProvider,
      ),
      onForegroundMessageStream: const Stream.empty(),
      onMessageOpenedAppStream: const Stream.empty(),
      storage: NotificationsStorage.I,
      settings: NotificationsSettingsStorage.I,
      currentPlatformService: CurrentPlatformService.I,
      getPhotoFile: globalProviderContainer
          .read(baseCacheManagerProvider)
          .getSingleFile,
    );
  }

  static void mockLocalInitialNotification(
    Notification expectedInitialNotification,
  ) {
    when(
      globalProviderContainer
          .read(localNotificationsPluginProvider)
          .getNotificationAppLaunchDetails(),
    ).thenAnswer(
      (_) async => NotificationAppLaunchDetails(
        true,
        notificationResponse: NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
          payload: expectedInitialNotification.id,
        ),
      ),
    );

    when(
      globalProviderContainer
          .read(notificationsStorageProvider)
          .readNotification(expectedInitialNotification.id),
    ).thenAnswer((_) async => expectedInitialNotification);
  }

  static List<Object> callArgumentsMatchFor({
    required int intervalInMilliseconds,
    required String name,
    required VoidCallback callback,
  }) {
    return [
      name.hashCode,
      true,
      true,
      true,
      anything,
      intervalInMilliseconds,
      true,
      PluginUtilities.getCallbackHandle(callback)!.toRawHandle(),
      {},
    ];
  }

  static void setUpAlarmManagerPlatformChannel(
    Future<dynamic> Function(MethodCall) onMethodCall,
  ) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          AndroidAlarmManager.channel,
          onMethodCall,
        );
  }

  static Override setUpInitializationService() {
    return initializationServiceProvider.overrideWithValue(
      MockInitializationService(),
    );
  }

  static Override setUpStorage() {
    return notificationsStorageProvider.overrideWithValue(
      MockNotificationsStorage(),
    );
  }

  static Override setUpFunctionsService() {
    return functionsServiceProvider.overrideWithValue(MockFunctionsService());
  }

  static Override setUpDatabaseService() {
    return databaseServiceProvider.overrideWithValue(MockDatabaseService());
  }

  static Override setUpAuthBloc() {
    final mockAuthBloc = MockAuthBloc();

    when(mockAuthBloc.isSignedIn).thenReturn(true);

    return authBlocProvider.overrideWithValue(mockAuthBloc);
  }

  static Override setUpLocalNotificationsPlugin() {
    return localNotificationsPluginProvider.overrideWithValue(
      MockFlutterLocalNotificationsPlugin(),
    );
  }

  static Future<Override> setUpFirebaseMessaging() async {
    final notificationSettings = MockNotificationSettings();
    when(
      notificationSettings.authorizationStatus,
    ).thenReturn(AuthorizationStatus.authorized);

    final mockFirebaseMessaging = MockFirebaseMessaging();
    when(mockFirebaseMessaging.requestPermission()).thenAnswer(
      (_) async => notificationSettings,
    );

    return firebaseMessagingProvider.overrideWithValue(mockFirebaseMessaging);
  }

  static Future<void> setUpPermissionHandler() async {
    final mockPermissionHandlerPlatform = MockPermissionHandlerPlatform();

    when(
      mockPermissionHandlerPlatform.requestPermissions(any),
    ).thenAnswer(
      (i) async => {i.positionalArguments[0][0]: PermissionStatus.granted},
    );

    PermissionHandlerPlatform.instance = mockPermissionHandlerPlatform;
  }

  static Override setUpNotificationsService() {
    final notificationsService = MockNotificationsService();

    return notificationsServiceProvider.overrideWithValue(notificationsService);
  }

  static Override setUpNotificationsSettingsStorage() {
    return notificationsSettingsProvider.overrideWithValue(
      MockNotificationsSettingsStorage(),
    );
  }

  static Override setUpCacheManager() {
    return baseCacheManagerProvider.overrideWithValue(
      MockBaseCacheManager(),
    );
  }

  static Override setUpCurrentPlatformService() {
    return currentPlatformServiceProvider.overrideWithValue(
      const CurrentPlatformService(PlatformValue.android),
    );
  }
}

class MockPermissionHandlerPlatform extends PermissionHandlerPlatform_
    with MockPlatformInterfaceMixin {}
