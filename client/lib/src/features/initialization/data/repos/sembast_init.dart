import 'dart:async';

import 'package:church_admin/src/core/graphql/gql_kv_store.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/repos/kv_database.dart';
import 'package:church_admin/src/core/repos/sync_kv_store.dart';
import 'package:church_admin/src/core/repos/sync_kv_store/kv_store/sembast_kv_store.dart';
import 'package:church_admin/src/core/repos/sync_kv_store/kv_store/sembast_serializable_kv_store.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/entity_kit/application/image_url_cache_service.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification_setting.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod/riverpod.dart';

class SembastInit implements Initializer {
  const SembastInit();

  @override
  Future<void> initialize(Ref ref) async {
    try {
      final mainSembastInstance = await ref.read(
        sembastProvider(KvDatabase.main).future,
      );
      final sharedSembastInstance = await ref.read(
        sembastProvider(KvDatabase.shared).future,
      );

      for (final legacyStoreName in GqlKvStore.legacyStoreNames) {
        await sharedSembastInstance.kv<Json>(legacyStoreName).clear();
      }

      await SyncKVStore.load<Json>(
        sharedSembastInstance.kv(GqlKvStore.storeName),
        loggingService: ref.read(loggingServiceProvider),
      );

      for (final legacyStoreName in UserPreferencesService.legacyStoreNames) {
        await mainSembastInstance.kv<Json>(legacyStoreName).clear();
      }
      await SyncKVStore.load<Object?>(
        mainSembastInstance.kv(UserPreferencesService.storeName),
        loggingService: ref.read(loggingServiceProvider),
      );

      await SyncKVStore.load<String>(
        sharedSembastInstance.kv(ImageUrlCacheService.storeName),
        loggingService: ref.read(loggingServiceProvider),
      );
      await SyncKVStore.load<NotificationSetting>(
        mainSembastInstance.serializableKv(
          'NotificationsSettings',
          fromJson: NotificationSetting.fromJson,
          toJson: (n) => n.toJson(),
        ),
        loggingService: ref.read(loggingServiceProvider),
      );
      await SyncKVStore.load<Map<dynamic, dynamic>>(
        mainSembastInstance.kv('HomeDailyDataIndexes'),
        loggingService: ref.read(loggingServiceProvider),
      );
    } catch (e, stackTrace) {
      debugPrint('Hive/Sembast initialization failed: $e');
      unawaited(
        ref
            .read(loggingServiceProvider)
            .exception(
              LogRecord(
                moduleName: '$SembastInit',
                eventName: 'initialize',
                error: e,
                stackTrace: stackTrace,
              ),
            ),
      );
      // Don't rethrow as this might be due to corrupted data and shouldn't prevent app startup
    }
  }
}
