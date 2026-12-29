import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_search_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/mock_database_service.dart';
import '../../../fakes/mock_image_url_cache_service.dart';
import '../../../test_provider_scope.dart';
import 'fake_home_dao.dart';

class HomeSearchBarHarness {
  final FakeHomeDao dao;

  HomeSearchBarHarness(this.dao);

  Future<void> pump(WidgetTester tester) async {
    final database = MockDatabaseService();
    when(() => database.home).thenReturn(dao);
    initGlobalProviderContainer([
      databaseServiceProvider.overrideWithValue(database),
      viewableObjectServiceProvider.overrideWith(
        (ref) => ViewableObjectService(
          router: KaiselRouter<AppRoute>(initial: const HomeScreenRoute()),
        ),
      ),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
    ]);

    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: const MaterialApp(
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: [Locale('ar', 'EG')],
            locale: Locale('ar', 'EG'),
            debugShowCheckedModeBanner: false,
            home: Scaffold(body: HomeSearchBar()),
          ),
        ),
      ),
    );
  }

  Future<void> openView(WidgetTester tester) async {
    await tester.tap(find.byType(HomeSearchBar));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField).last, text);
    await tester.pump();
  }
}
