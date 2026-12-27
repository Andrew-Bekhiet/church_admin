import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service_callbacks.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:riverpod/riverpod.dart';

class FlutterLocalNotificationsInit implements Initializer {
  const FlutterLocalNotificationsInit();

  @override
  Future<void> initialize(Ref ref) async {
    final localNotificationsPlugin = ref.read(
      localNotificationsPluginProvider,
    );

    final bool initialized =
        await localNotificationsPlugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
            iOS: DarwinInitializationSettings(),
          ),
          onDidReceiveNotificationResponse:
              NotificationsServiceCallbacks.onForegroundNotificationTap,
          onDidReceiveBackgroundNotificationResponse:
              NotificationsServiceCallbacks.onBackgroundNotificationTap,
        ) ??
        false;

    if (!initialized) {
      throw Exception(
        'FlutterLocalNotificationsInit failed to initialize',
      );
    }
  }
}
