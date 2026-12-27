import 'package:church_admin/church_admin.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:riverpod/riverpod.dart';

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
