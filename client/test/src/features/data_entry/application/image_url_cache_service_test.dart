import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/functions_service.dart';
import 'package:church_admin/src/features/data_entry/application/image_url_cache_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/functions_object_image_info.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:file/memory.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_box.dart';

class MockBaseCacheManager extends Mock implements BaseCacheManager {}

class MockFunctionsService extends Mock implements FunctionsService {}

void main() {
  tearDown(resetGlobalProviderContainer);

  test(
    'Image Url Cache Service: isUrlExpired',
    () async {
      final unit = ImageUrlCacheService(
        box: FakeSyncKVStore(),
        cacheManager: MockBaseCacheManager(),
      );

      final testExpiredUrl = Uri(
        host: 'example.com',
        path: 'file.jpg',
        queryParameters: {
          'X-Goog-Date': DateTime.utc(2024).toIso8601String(),
          'X-Goog-Expires': const Duration(minutes: 2).inSeconds.toString(),
        },
      );

      final testNotExpiredUrl = Uri(
        host: 'example.com',
        path: 'file.jpg',
        queryParameters: {
          'X-Goog-Date': DateTime.utc(2100).toIso8601String(),
          'X-Goog-Expires': const Duration(minutes: 2).inSeconds.toString(),
        },
      );

      expect(unit.isUrlExpired(testExpiredUrl.toString()), isTrue);
      expect(unit.isUrlExpired(testNotExpiredUrl.toString()), isFalse);
    },
  );

  test(
    'Image Url Cache Service: isUrlFileCached',
    () async {
      final baseCacheManager = getMockedCacheManager('cachedUrl');

      final unit = ImageUrlCacheService(
        box: FakeSyncKVStore(),
        cacheManager: baseCacheManager,
      );

      expect(unit.isUrlFileCachedAndValid('cachedUrl'), completion(isTrue));
      expect(unit.isUrlFileCachedAndValid('uncachedUrl'), completion(isFalse));
    },
  );

  test(
    'Image Url Cache Service: getImageUrl',
    () async {
      // Setup:
      final baseCacheManager = getMockedCacheManager('cachedUrl');

      final testExpiredUrl = Uri(
        host: 'example.com',
        path: 'file.jpg',
        queryParameters: {
          'X-Goog-Date': DateTime.utc(2024).toIso8601String(),
          'X-Goog-Expires': const Duration(minutes: 2).inSeconds.toString(),
        },
      );

      final testNotExpiredUrl = Uri(
        host: 'example.com',
        path: 'file.jpg',
        queryParameters: {
          'X-Goog-Date': DateTime.utc(2100).toIso8601String(),
          'X-Goog-Expires': const Duration(minutes: 2).inSeconds.toString(),
        },
      );

      registerFunctionsService(
        getMockedFunctionsSrvc('id', testNotExpiredUrl.toString()),
      );

      final box = FakeSyncKVStore<String>();
      final unit = ImageUrlCacheService(
        box: box,
        cacheManager: baseCacheManager,
      );

      final person = Person(
        id: 'id',
        name: 'name',
        photoUpdatedAt: DateTime.utc(2026, 12, 7),
      );

      // Test:
      expect(
        await unit.getImageUrl(person.imageInfo),
        testNotExpiredUrl.toString(),
      );
      expect(
        box.get(person.imageInfo.cacheKey),
        '${person.imageInfo.lastUpdatedTime!.toIso8601String()}|$testNotExpiredUrl',
      );
      expect(
        await unit.getImageUrl(person.imageInfo),
        testNotExpiredUrl.toString(),
      );

      box.put(
        person.imageInfo.cacheKey,
        '${person.imageInfo.lastUpdatedTime!.toIso8601String()}|$testExpiredUrl',
      );
      expect(
        await unit.getImageUrl(person.imageInfo),
        testNotExpiredUrl.toString(),
      );
    },
  );

  test(
    'an expired url stays in use while the displayed photo is on disk',
    () async {
      final person = Person(
        id: 'id',
        name: 'name',
        photoUpdatedAt: DateTime(2024),
      );
      final expiredUrl = Uri(
        host: 'example.com',
        path: 'file.jpg',
        queryParameters: {
          'X-Goog-Date': DateTime(2024).toIso8601String(),
          'X-Goog-Expires': const Duration(minutes: 5).inSeconds.toString(),
        },
      ).toString();
      final box = FakeSyncKVStore<String>()
        ..put(
          person.imageInfo.cacheKey,
          '${person.imageInfo.lastUpdatedTime!.toIso8601String()}|$expiredUrl',
        );
      registerFunctionsService(getMockedFunctionsSrvc('id', 'freshUrl'));

      final unit = ImageUrlCacheService(
        box: box,
        cacheManager: getMockedCacheManager(person.imageInfo.photoCacheKey),
      );

      expect(await unit.getImageUrl(person.imageInfo), expiredUrl);
    },
  );

  test('a photo whose update time is unknown is still shown', () async {
    const imageInfo = FunctionsObjectImageInfo('persons', 'id');
    const downloadUrl = 'https://example.com/file.jpg';
    registerFunctionsService(getMockedFunctionsSrvc('id', downloadUrl));

    final unit = ImageUrlCacheService(
      box: FakeSyncKVStore(),
      cacheManager: getMockedCacheManager('cachedUrl'),
    );

    expect(await unit.getImageUrl(imageInfo), downloadUrl);
  });
}

MockBaseCacheManager getMockedCacheManager(String cachedUrl) {
  final baseCacheManager = MockBaseCacheManager();

  when(() => baseCacheManager.getFileFromCache(any())).thenAnswer(
    (i) async => i.positionalArguments.first == cachedUrl
        ? FileInfo(
            MemoryFileSystem().file('path'),
            FileSource.Cache,
            DateTime.utc(2100),
            cachedUrl,
          )
        : null,
  );

  when(
    () => baseCacheManager.getSingleFile(any(), key: any(named: 'key')),
  ).thenAnswer(
    (i) async => MemoryFileSystem().file(i.positionalArguments.first as String),
  );
  when(() => baseCacheManager.removeFile(any())).thenAnswer((_) async {});

  return baseCacheManager;
}

void registerFunctionsService(MockFunctionsService mockFunctionsService) {
  initGlobalProviderContainer(
    [functionsServiceProvider.overrideWithValue(mockFunctionsService)],
  );
}

MockFunctionsService getMockedFunctionsSrvc(
  String personId,
  String urlFromNetwork,
) {
  final mockFunctionsService = MockFunctionsService();

  when(
    () => mockFunctionsService.getDownloadUrl('persons', personId),
  ).thenAnswer((_) async => urlFromNetwork);

  return mockFunctionsService;
}
