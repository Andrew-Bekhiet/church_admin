import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/repos/kv_database.dart';
import 'package:church_admin/src/core/repos/sync_kv_store.dart';
import 'package:church_admin/src/core/repos/sync_kv_store/kv_store/sembast_kv_store.dart';
import 'package:church_admin/src/features/data_entry/application/image_url_cache_migration.dart';
import 'package:church_admin/src/features/data_entry/application/image_url_cache_service.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';

class ImageUrlCacheMigrationInit implements Initializer {
  const ImageUrlCacheMigrationInit();

  @override
  Future<void> initialize() async {
    final sharedSembastInstance = await globalProviderContainer.read(
      sembastProvider(KvDatabase.shared).future,
    );

    final migration = ImageUrlCacheMigration(
      legacyStore: sharedSembastInstance.kv<String>(
        ImageUrlCacheService.legacyStoreName,
      ),
      box: SyncKVStore.fromLoaded<String>(ImageUrlCacheService.storeName),
      cacheManager: globalProviderContainer.read(baseCacheManagerProvider),
    );

    unawaited(
      migration.run().catchError(
        (Object e, StackTrace stackTrace) => LoggingService.I.warning(
          LogRecord(
            message: 'Image url cache migration failed',
            moduleName: '$ImageUrlCacheMigrationInit',
            error: e,
            stackTrace: stackTrace,
          ),
        ),
      ),
    );
  }
}
