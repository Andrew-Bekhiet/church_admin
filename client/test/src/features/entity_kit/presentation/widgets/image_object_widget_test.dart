import 'package:cached_network_image/cached_network_image.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/object_image_info.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:photo_view/photo_view.dart';

import '../../../../material_ui_test_app.dart';
import '../../support/image_object_widget_fixture.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(const ObjectImageInfo('table', 'id'));
    registerFallbackValue(Person(id: 'id', name: 'name'));
  });
  setUp(ImageObjectWidgetFixture.setUp);
  tearDown(resetGlobalProviderContainer);

  testWidgets(
    'Image Object Widget => no image',
    (tester) async {
      final unit = Person(id: 'id', name: 'name');

      await tester.pumpWidget(
        MaterialUiTestApp(
          child: Scaffold(
            body: ImageObjectWidget(
              unit,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        tester.widget<Icon>(find.byKey(ImageObjectWidgetKeys.defaultIcon)).icon,
        Symbols.person,
      );
    },
  );

  testWidgets(
    'Image Object Widget => has image',
    (tester) async {
      final person = Person(
        id: 'id',
        name: 'name',
        photoUpdatedAt: DateTime.utc(2026, 12, 7),
      );

      final freshImageFinder = find.descendant(
        of: find.byType(ImageObjectWidget),
        matching: find.byWidgetPredicate(
          (p) {
            if (p is! Image || p.image is! ResizeImage) return false;

            final imageProvider = (p.image as ResizeImage).imageProvider;

            if (imageProvider is! CachedNetworkImageProvider) return false;

            return imageProvider.url == 'imageUrl' &&
                imageProvider.cacheKey == person.imageInfo.photoCacheKey &&
                imageProvider.cacheManager ==
                    ImageObjectWidgetFixture.container.read(
                      baseCacheManagerProvider,
                    );
          },
        ),
      );

      final staleImageFinder = find.descendant(
        of: find.byType(ImageObjectWidget),
        matching: find.byWidgetPredicate(
          (p) {
            if (p is! Image || p.image is! ResizeImage) return false;

            final imageProvider = (p.image as ResizeImage).imageProvider;

            if (imageProvider is! CachedNetworkImageProvider) return false;

            return imageProvider.url == 'maybeExpiredImageUrl' &&
                imageProvider.cacheKey == person.imageInfo.photoCacheKey &&
                imageProvider.cacheManager ==
                    ImageObjectWidgetFixture.container.read(
                      baseCacheManagerProvider,
                    );
          },
        ),
      );

      await tester.pumpWidget(
        MaterialUiTestApp(
          child: Scaffold(
            body: ImageObjectWidget(
              person,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        freshImageFinder,
        findsOneWidget,
      );
      expect(
        staleImageFinder,
        findsNothing,
      );

      await tester.pump(const Duration(milliseconds: 120));

      expect(
        freshImageFinder,
        findsOneWidget,
      );
      expect(
        staleImageFinder,
        findsNothing,
      );
    },
  );

  testWidgets(
    'Image Object Widget => circleCrop',
    (tester) async {
      final person = Person(
        id: 'id',
        name: 'name',
        photoUpdatedAt: DateTime.utc(2026, 12, 7),
      );

      await tester.pumpWidget(
        MaterialUiTestApp(
          child: Scaffold(
            body: ImageObjectWidget(
              person,
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(ImageObjectWidget),
          matching: find.descendant(
            of: find.byWidgetPredicate(
              (w) =>
                  w is Material &&
                  w.shape is CircleBorder &&
                  w.clipBehavior != Clip.none,
            ),
            matching: find.byType(CachedNetworkImage),
          ),
        ),
        findsOneWidget,
      );

      await tester.pump(const Duration(milliseconds: 120));

      expect(
        find.descendant(
          of: find.byType(ImageObjectWidget),
          matching: find.descendant(
            of: find.byWidgetPredicate(
              (w) =>
                  w is Material &&
                  w.shape is CircleBorder &&
                  w.clipBehavior != Clip.none,
            ),
            matching: find.byType(CachedNetworkImage),
          ),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Image Object Widget => circleCrop: false',
    (tester) async {
      final person = Person(
        id: 'id',
        name: 'name',
        photoUpdatedAt: DateTime.utc(2026, 12, 7),
      );

      await tester.pumpWidget(
        MaterialUiTestApp(
          child: Scaffold(
            body: ImageObjectWidget(
              person,
              circleCrop: false,
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(ImageObjectWidget),
          matching: find.descendant(
            of: find.byWidgetPredicate(
              (w) =>
                  w is Material &&
                  w.shape is RoundedRectangleBorder &&
                  w.clipBehavior != Clip.none,
            ),
            matching: find.byType(CachedNetworkImage),
          ),
        ),
        findsOneWidget,
      );

      await tester.pump(const Duration(milliseconds: 120));

      expect(
        find.descendant(
          of: find.byType(ImageObjectWidget),
          matching: find.descendant(
            of: find.byWidgetPredicate(
              (w) =>
                  w is Material &&
                  w.shape is RoundedRectangleBorder &&
                  w.clipBehavior != Clip.none,
            ),
            matching: find.byType(CachedNetworkImage),
          ),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Image Object Widget => onTap',
    (tester) async {
      final person = Person(
        id: 'id',
        name: 'name',
        photoUpdatedAt: DateTime.utc(2026, 12, 7),
      );

      await tester.pumpWidget(
        MaterialUiTestApp(
          child: Scaffold(
            body: ImageObjectWidget(
              person,
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 120));
      await tester.tap(find.byType(ImageObjectWidget));
      await tester.pump(const Duration(milliseconds: 120));

      expect(
        find.byType(PhotoView, skipOffstage: false),
        findsOneWidget,
      );
    },
  );
}
