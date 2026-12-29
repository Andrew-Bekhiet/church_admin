import 'package:church_admin/src/core/repos/sync_kv_store/kv_store.dart';
import 'package:church_admin/src/features/auth/data/repos/user_data_wiper.dart';
import 'package:church_admin/src/features/notifications/data/repos/notifications_storage.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';

class NotificationsStorageImpl implements NotificationsStorage {
  final KVStore<Notification> _store;

  NotificationsStorageImpl(
    this._store, {
    required UserDataWiper userDataWiper,
  }) {
    userDataWiper.register(clear);
  }

  @override
  Future<void> writeNotification(Notification notification) async {
    await _store.put(notification.id, notification);
  }

  @override
  Future<Notification?> readNotification(String notificationId) async =>
      _store.get(notificationId);

  @override
  Future<void> clear() => _store.clear();
}
