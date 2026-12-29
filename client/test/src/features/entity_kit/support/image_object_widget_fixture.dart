import 'dart:convert';
import 'dart:typed_data';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/features/entity_kit/application/image_url_cache_service.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/i_image.dart';
import 'package:file/file.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:mocktail/mocktail.dart';

abstract final class ImageObjectWidgetFixture {
  static late ProviderContainer container;

  static final transparentImage = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAY'
    'AAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEh'
    'QGAhKmMIQAAAABJRU5ErkJggg==',
  );

  static final twoPixelWideTransparentImage = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAIAAAABCAY'
    'AAAD0In+KAAAAC0lEQVR4nGNggAIAAAkAA'
    'ftSuKkAAAAASUVORK5CYII=',
  );

  static void setUp() {
    final overrides = [
      setUpCacheManager(),
      setUpImageUrlCacheService(),
      setUpViewableObjectService(),
    ];

    container = initGlobalProviderContainer(overrides);
  }

  static Override setUpCacheManager() {
    final mockBaseCacheManager = MockBaseCacheManager();

    when(
      () => mockBaseCacheManager.getFileStream(
        any(),
        key: any(named: 'key'),
        headers: any(named: 'headers'),
        withProgress: any(named: 'withProgress'),
      ),
    ).thenAnswer((i) async* {
      final url = i.positionalArguments.first;
      final length = transparentImage.length;

      yield DownloadProgress(url, length, length);

      yield FileInfo(
        MockFile(),
        FileSource.Cache,
        DateTime(2050),
        url,
      );

      yield DownloadProgress(url, length, length);
    });

    return baseCacheManagerProvider.overrideWithValue(mockBaseCacheManager);
  }

  static Override setUpImageUrlCacheService() {
    final imageUrlCacheService = MockImageUrlCacheService();
    when(
      () => imageUrlCacheService.getCachedImageUrl(any()),
    ).thenReturn('maybeExpiredImageUrl');
    when(
      () => imageUrlCacheService.getImageUrl(any()),
    ).thenAnswer((_) => Future.value('imageUrl'));

    return imageUrlCacheServiceProvider.overrideWithValue(imageUrlCacheService);
  }

  static Override setUpViewableObjectService() {
    final viewableObjectService = MockViewableObjectService();

    when(
      () => viewableObjectService.getDefaultIconFor<IImage>(any()),
    ).thenReturn(Symbols.person);

    return viewableObjectServiceProvider.overrideWithValue(
      viewableObjectService,
    );
  }
}

class MockImageUrlCacheService extends Mock implements ImageUrlCacheService {}

class MockViewableObjectService extends Mock implements ViewableObjectService {}

class MockBaseCacheManager extends Mock implements BaseCacheManager {}

class MockFile extends Fake implements File {
  final Uint8List bytes;

  MockFile([Uint8List? bytes])
    : bytes = bytes ?? ImageObjectWidgetFixture.transparentImage;

  @override
  Uint8List readAsBytesSync() {
    return bytes;
  }

  @override
  Future<Uint8List> readAsBytes() async {
    return readAsBytesSync();
  }
}
