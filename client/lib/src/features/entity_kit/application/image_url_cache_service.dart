import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/repos/sync_kv_store.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/object_image_info.dart';
import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:universal_io/io.dart';

class ImageUrlCacheService {
  static ImageUrlCacheService get I =>
      globalProviderContainer.read(imageUrlCacheServiceProvider);

  static const String storeName = 'ImageUrlsCacheV2';
  static const String legacyStoreName = 'ImageUrlsCache';

  final SyncKVStore<String> box;
  final BaseCacheManager cacheManager;
  final FunctionsService _functionsService;

  ImageUrlCacheService({
    required this.box,
    required this.cacheManager,
    required this._functionsService,
  });

  Future<File> getImageFile(ObjectImageInfo imageInfo) async {
    return cacheManager.getSingleFile(
      await getImageUrl(imageInfo),
      key: imageInfo.photoCacheKey,
    );
  }

  /// Returns cached url if available and its file is cached or if its not expired
  /// otherwise returns a fresh download url
  Future<String> getImageUrl(ObjectImageInfo imageObject) async {
    final cachedImageUrl = getCachedImageUrl(imageObject);

    if (cachedImageUrl != null &&
        (!isUrlExpired(cachedImageUrl) ||
            await isUrlFileCachedAndValid(imageObject.photoCacheKey))) {
      return SynchronousFuture(cachedImageUrl);
    }

    return _getUrlAndSaveToCache(imageObject);
  }

  String? getCachedImageUrl(ObjectImageInfo imageInfo) {
    final cachedData = box.get(imageInfo.cacheKey);

    if (cachedData == null) return null;

    final cacheLastUpdatedTime = DateTime.parse(cachedData.split('|').first);
    final cachedUrl = cachedData.split('|').last;

    if (cacheLastUpdatedTime != imageInfo.lastUpdatedTime) {
      return null;
    }

    return cachedUrl;
  }

  Future<bool> isUrlFileCachedAndValid(String cacheKey) async {
    final cacheFile = await cacheManager.getFileFromCache(cacheKey);

    return cacheFile != null && cacheFile.validTill.isAfter(clock.now());
  }

  bool isUrlExpired(String url) {
    final queryParameters = Uri.parse(url).queryParameters;

    if (queryParameters case {
      'X-Goog-Date': final String rawCreatedAt,
      'X-Goog-Expires': final String rawExpiresInSeconds,
    }) {
      final createdAt = DateTime.parse(rawCreatedAt);
      final expiresInSeconds = int.parse(rawExpiresInSeconds);

      final expiresAt = createdAt.add(Duration(seconds: expiresInSeconds));

      return expiresAt.isBefore(clock.now());
    }

    return true;
  }

  Future<String> _getUrlAndSaveToCache(ObjectImageInfo imageInfo) async {
    final downloadUrl = await _functionsService.getDownloadUrl(
      imageInfo.table,
      imageInfo.id,
    );

    await _updateFileAndUrlCache(imageInfo, downloadUrl);

    return downloadUrl;
  }

  Future<void> _updateFileAndUrlCache(
    ObjectImageInfo imageInfo,
    String url,
  ) async {
    final cacheKey = imageInfo.cacheKey;
    final lastUpdatedTime = imageInfo.lastUpdatedTime;
    if (lastUpdatedTime == null) return;

    final updatedTime = lastUpdatedTime.toIso8601String();

    final oldCache = box.get(cacheKey);

    box.put(cacheKey, '$updatedTime|$url');

    if (oldCache == null) return;

    final [oldUpdatedTime, _] = oldCache.split('|');

    if (oldUpdatedTime == updatedTime) return;

    await cacheManager.removeFile(
      ObjectImageInfo.photoCacheKeyOf(cacheKey, DateTime.parse(oldUpdatedTime)),
    );
  }
}
