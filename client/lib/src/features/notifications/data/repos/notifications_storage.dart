import 'package:church_admin/src/features/notifications/domain/models/notification.dart';

abstract interface class NotificationsStorage {
  Future<void> writeNotification(Notification notification);

  Future<Notification?> readNotification(String notificationId);

  Future<void> clear();
}
