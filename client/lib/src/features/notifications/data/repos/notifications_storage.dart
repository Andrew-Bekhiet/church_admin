import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';

abstract interface class NotificationsStorage {
  static NotificationsStorage get I =>
      globalProviderContainer.read(notificationsStorageProvider);

  Future<void> writeNotification(Notification notification);

  Future<Notification?> readNotification(String notificationId);

  Future<void> clear();
}
