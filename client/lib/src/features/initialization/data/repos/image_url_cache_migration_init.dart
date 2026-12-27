import 'dart:async';

import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/repos/kv_database.dart';
import 'package:church_admin/src/core/repos/sync_kv_store.dart';
import 'package:church_admin/src/core/repos/sync_kv_store/kv_store/sembast_kv_store.dart';
import 'package:church_admin/src/features/entity_kit/application/image_url_cache_migration.dart';
import 'package:church_admin/src/features/entity_kit/application/image_url_cache_service.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:riverpod/riverpod.dart';

class ImageUrlCacheMigrationInit implements Initializer {
  const ImageUrlCacheMigrationInit();

  @override
  Future<void> initialize(Ref ref) async {
    final loggingService = ref.read(loggingServiceProvider);
    final sharedSembastInstance = await ref.read(
      sembastProvider(KvDatabase.shared).future,
    );

    final migration = ImageUrlCacheMigration(
      legacyStore: sharedSembastInstance.kv<String>(
        ImageUrlCacheService.legacyStoreName,
      ),
      box: SyncKVStore.fromLoaded<String>(ImageUrlCacheService.storeName),
      cacheManager: ref.read(baseCacheManagerProvider),
    );

    unawaited(
      migration.run().catchError(
        (Object e, StackTrace stackTrace) => loggingService.warning(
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
