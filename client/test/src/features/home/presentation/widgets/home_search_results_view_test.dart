import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/data_entry/application/viewable_object_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/home/application/home_search_state.dart';
import 'package:church_admin/src/features/home/domain/models/home_search_results.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_search_results_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../shown_texts.dart';
import '../../../../utils.dart';
import '../../support/home_widget_pump.dart';

void main() {
  const family = Family(id: '1', name: 'عائلة مينا');
  const area = Area(id: '2', name: 'منطقة الورديان');

  setUp(() {
    initGlobalProviderContainer([
      viewableObjectServiceProvider.overrideWith(
        (ref) => ViewableObjectService(
          router: KaiselRouter<AppRoute>(initial: const HomeScreenRoute()),
        ),
      ),
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
    ]);
  });

  tearDown(defaultTearDown);

  testWidgets('loading shows a spinner', (tester) async {
    await HomeSearchResultsViewPump.pump(tester, const HomeSearchLoading());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('failed says the search failed', (tester) async {
    await HomeSearchResultsViewPump.pump(
      tester,
      HomeSearchFailed(Exception('boom')),
    );

    expect(
      tester.textIn(find.byKey(HomeSearchResultsViewKeys.failedMessage)),
      'حدث خطأ أثناء البحث، حاول مرة أخرى',
    );
  });

  group('found', () {
    final sections = const HomeSearchResults(
      families: [family],
      areas: [area],
    ).sections;

    testWidgets('titles each section with its label', (tester) async {
      await HomeSearchResultsViewPump.pump(tester, HomeSearchFound(sections));

      for (final section in sections) {
        expect(
          tester.textIn(
            find.byKey(HomeSearchResultsViewKeys.sectionTitleFor(section)),
          ),
          section.label,
        );
      }
    });

    testWidgets('separates the items of a section with dividers', (
      tester,
    ) async {
      const second = Family(id: '3', name: 'عائلة مرقس');
      final section = const HomeSearchResults(
        families: [family, second],
      ).sections;

      await HomeSearchResultsViewPump.pump(tester, HomeSearchFound(section));

      expect(find.byType(Divider), findsOneWidget);
    });
  });
}

abstract final class HomeSearchResultsViewPump {
  static Future<void> pump(WidgetTester tester, HomeSearchState state) {
    return HomeWidgetPump.pump(tester, HomeSearchResultsView(state: state));
  }
}
