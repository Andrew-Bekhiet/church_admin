import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/advanced_query.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/advanced_search/presentation/screens/advanced_search_screen.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/multi_object_selection_field.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/unanswered_graphql_client.dart';
import '../../../../material_ui_test_app.dart';

void main() {
  final types = AdvancedQueriesMetadata();

  setUp(
    () => initGlobalProviderContainer([
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
      graphQLClientProvider.overrideWithValue(UnansweredGraphQLClient()),
      loggingServiceProvider.overrideWithValue(FakeLoggingService()),
      analyticsServiceProvider.overrideWithValue(
        AnalyticsService(const [], FakeLoggingService()),
      ),
    ]),
  );
  tearDown(resetGlobalProviderContainer);

  Future<void> openScreen(
    WidgetTester tester, {
    AdvancedQuery? initialQuery,
  }) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: AdvancedSearchScreen(initialQuery: initialQuery),
      ),
    );
  }

  testWidgets('offers the types that have a list, and no others', (
    tester,
  ) async {
    await openScreen(tester);

    await tester.tap(
      find.byKey(AdvancedSearchScreenKeys.queryableTypeDropdown),
    );
    await tester.pumpAndSettle();

    for (final offered in [types.person, types.$class, types.tag]) {
      expect(
        find.byKey(AdvancedSearchScreenKeys.queryableTypeItem(offered)),
        findsWidgets,
      );
    }
    for (final withoutList in [types.martialStatus, types.address]) {
      expect(
        find.byKey(AdvancedSearchScreenKeys.queryableTypeItem(withoutList)),
        findsNothing,
      );
    }
  });

  testWidgets('a condition on a type with a list is answered from that list', (
    tester,
  ) async {
    await openScreen(
      tester,
      initialQuery: AdvancedQuery(
        queryableType: types.person,
        filters: [
          Filter(
            PersonFields().studyYear,
            MultiSelectOperator.values.first,
            null,
          ),
        ],
      ),
    );

    expect(
      find.byWidgetPredicate((widget) => widget is MultiObjectSelectionField),
      findsOneWidget,
    );
  });
}
