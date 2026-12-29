import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/repos/kv_database.dart';
import 'package:church_admin/src/core/repos/sync_kv_store.dart';
import 'package:church_admin/src/core/repos/sync_kv_store/kv_store/sembast_serializable_kv_store.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:church_admin/src/features/notifications/application/this_device_push_registration.dart';
import 'package:church_admin/src/features/notifications/data/repos/notifications_settings_storage.dart';
import 'package:church_admin/src/features/notifications/data/repos/notifications_storage.dart';
import 'package:church_admin/src/features/notifications/data/repos/notifications_storage_impl.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification_setting.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:riverpod/riverpod.dart';

final localNotificationsPluginProvider =
    Provider<FlutterLocalNotificationsPlugin>(
      (_) => FlutterLocalNotificationsPlugin(),
    );

final thisDevicePushRegistrationProvider = Provider<ThisDevicePushRegistration>(
  (ref) => ThisDevicePushRegistration(
    firebaseMessaging: ref.watch(firebaseMessagingProvider),
    functionsService: ref.watch(functionsServiceProvider),
    loggingService: ref.watch(loggingServiceProvider),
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
    settings: ref.watch(notificationsSettingsProvider),
    currentPlatformService: ref.watch(currentPlatformServiceProvider),
    getPhotoFile: (url) =>
        ref.read(baseCacheManagerProvider).getSingleFile(url),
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
  (_) => NotificationsSettingsStorage(
    SyncKVStore.fromLoaded<NotificationSetting>('NotificationsSettings'),
  ),
);
