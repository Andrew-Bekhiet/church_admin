import 'dart:async';

import 'package:church_admin/src/core/graphql/gql_kv_store.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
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

class SembastInit implements Initializer {
  const SembastInit();

  @override
  Future<void> initialize() async {
    try {
      final mainSembastInstance = await globalProviderContainer.read(
        sembastProvider(KvDatabase.main).future,
      );
      final sharedSembastInstance = await globalProviderContainer.read(
        sembastProvider(KvDatabase.shared).future,
      );

      for (final legacyStoreName in GqlKvStore.legacyStoreNames) {
        await sharedSembastInstance.kv<Json>(legacyStoreName).clear();
      }

      await SyncKVStore.load<Json>(
        sharedSembastInstance.kv(GqlKvStore.storeName),
        loggingService: LoggingService.I,
      );

      for (final legacyStoreName in UserPreferencesService.legacyStoreNames) {
        await mainSembastInstance.kv<Json>(legacyStoreName).clear();
      }
      await SyncKVStore.load<Object?>(
        mainSembastInstance.kv(UserPreferencesService.storeName),
        loggingService: LoggingService.I,
      );

      await SyncKVStore.load<String>(
        sharedSembastInstance.kv(ImageUrlCacheService.storeName),
        loggingService: LoggingService.I,
      );
      await SyncKVStore.load<NotificationSetting>(
        mainSembastInstance.serializableKv(
          'NotificationsSettings',
          fromJson: NotificationSetting.fromJson,
          toJson: (n) => n.toJson(),
        ),
        loggingService: LoggingService.I,
      );
      await SyncKVStore.load<Map<dynamic, dynamic>>(
        mainSembastInstance.kv('HomeDailyDataIndexes'),
        loggingService: LoggingService.I,
      );
    } catch (e, stackTrace) {
      debugPrint('Hive/Sembast initialization failed: $e');
      unawaited(
        LoggingService.I.exception(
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
