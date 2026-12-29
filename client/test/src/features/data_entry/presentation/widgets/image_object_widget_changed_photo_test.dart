import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/data_entry/domain/models/functions_object_image_info.dart';
import 'package:church_admin/src/features/data_entry/domain/models/object_image_info.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/image_object_widget.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../material_ui_test_app.dart';
import '../../support/image_object_widget_fixture.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(const FunctionsObjectImageInfo('table', 'id'));
    registerFallbackValue(Person(id: 'id', name: 'name'));
  });
  setUp(ImageObjectWidgetFixture.setUp);
  tearDown(resetGlobalProviderContainer);

  testWidgets(
    'Image Object Widget => reused for an uncached object, '
    'never requests the previous object url under the new cache key',
    (tester) async {
      final personA = Person(
        id: 'a',
        name: 'a',
        photoUpdatedAt: DateTime(2024),
      );
      final personB = Person(
        id: 'b',
        name: 'b',
        photoUpdatedAt: DateTime(2024),
      );

      final urlCompleters = <String, Completer<String>>{};
      final imageUrlCacheService = globalProviderContainer.read(
        imageUrlCacheServiceProvider,
      ) as MockImageUrlCacheService;
      when(
        () => imageUrlCacheService.getCachedImageUrl(any()),
      ).thenReturn(null);
      when(() => imageUrlCacheService.getImageUrl(any())).thenAnswer(
        (i) => urlCompleters
            .putIfAbsent(
              (i.positionalArguments.first as ObjectImageInfo).cacheKey,
              Completer.new,
            )
            .future,
      );

      await tester.pumpWidget(
        MaterialUiTestApp(child: Scaffold(body: ImageObjectWidget(personA))),
      );
      urlCompleters[personA.imageInfo.cacheKey]!.complete('urlA');
      await tester.pump();

      await tester.pumpWidget(
        MaterialUiTestApp(child: Scaffold(body: ImageObjectWidget(personB))),
      );
      await tester.pump();

      final cacheManager = globalProviderContainer.read(
        baseCacheManagerProvider,
      ) as MockBaseCacheManager;
      verifyNever(
        () => cacheManager.getFileStream(
          'urlA',
          key: personB.imageInfo.photoCacheKey,
          headers: any(named: 'headers'),
          withProgress: any(named: 'withProgress'),
        ),
      );

      urlCompleters[personB.imageInfo.cacheKey]!.complete('urlB');
      await tester.pump();
    },
  );

  testWidgets(
    'a person whose photo was replaced shows the new photo',
    (tester) async {
      final personWithOldPhoto = Person(
        id: 'id',
        name: 'name',
        photoUpdatedAt: DateTime(2024),
      );
      final personWithNewPhoto = personWithOldPhoto.copyWith(
        photoUpdatedAt: DateTime(2025),
      );
      final photoUrls = {
        personWithOldPhoto.photoUpdatedAt: 'oldPhotoUrl',
        personWithNewPhoto.photoUpdatedAt: 'newPhotoUrl',
      };
      final photoBytesByUrl = {
        'oldPhotoUrl': ImageObjectWidgetFixture.transparentImage,
        'newPhotoUrl': ImageObjectWidgetFixture.twoPixelWideTransparentImage,
      };

      final imageUrlCacheService = globalProviderContainer.read(
        imageUrlCacheServiceProvider,
      ) as MockImageUrlCacheService;
      when(() => imageUrlCacheService.getCachedImageUrl(any())).thenAnswer(
        (i) =>
            photoUrls[(i.positionalArguments.first as ObjectImageInfo)
                .lastUpdatedTime],
      );
      when(() => imageUrlCacheService.getImageUrl(any())).thenAnswer(
        (i) async =>
            photoUrls[(i.positionalArguments.first as ObjectImageInfo)
                .lastUpdatedTime]!,
      );
      final cacheManager = globalProviderContainer.read(
        baseCacheManagerProvider,
      ) as MockBaseCacheManager;
      when(
        () => cacheManager.getFileStream(
          any(),
          key: any(named: 'key'),
          headers: any(named: 'headers'),
          withProgress: any(named: 'withProgress'),
        ),
      ).thenAnswer((i) async* {
        final url = i.positionalArguments.first as String;

        yield FileInfo(
          MockFile(photoBytesByUrl[url]),
          FileSource.Cache,
          DateTime(2050),
          url,
        );
      });

      Future<int?> displayedPhotoWidth() async {
        await tester.pump();

        final photo = find.descendant(
          of: find.byType(ImageObjectWidget),
          matching: find.byType(Image),
        );
        await tester.runAsync(
          () => precacheImage(
            tester.widget<Image>(photo).image,
            tester.element(photo),
          ),
        );
        await tester.pump();

        return tester.widget<RawImage>(find.byType(RawImage)).image?.width;
      }

      await tester.pumpWidget(
        MaterialUiTestApp(
          child: Scaffold(body: ImageObjectWidget(personWithOldPhoto)),
        ),
      );
      expect(await displayedPhotoWidth(), 1);

      await tester.pumpWidget(
        MaterialUiTestApp(
          child: Scaffold(body: ImageObjectWidget(personWithNewPhoto)),
        ),
      );

      expect(await displayedPhotoWidth(), 2);
    },
  );
}
