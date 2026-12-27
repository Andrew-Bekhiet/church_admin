import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/application/queryable_fields.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/advanced_query.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/dot_field.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/list_arrangement.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/boolean_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/logical_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/string_operator.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/advanced_search/presentation/controllers/advanced_search_controller.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/list_arrangement_sheet.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/order_by_widget.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_logging_service.dart';
import '../../../../fakes/unanswered_graphql_client.dart';
import '../../../../test_provider_scope.dart';

class MockFeatureFlagsRepository extends Mock
    implements FeatureFlagsRepository {}

void main() {
  late MockFeatureFlagsRepository flags;
  late StreamController<void> configChanges;
  late QueryableFields fields;

  setUp(() {
    flags = MockFeatureFlagsRepository();
    configChanges = StreamController<void>.broadcast();
    when(() => flags.enableDataChecks).thenReturn(false);
    when(() => flags.onConfigChanged).thenAnswer((_) => configChanges.stream);
    fields = QueryableFields(
      dataChecksEnabled: () => flags.enableDataChecks,
    );
    initGlobalProviderContainer([
      featureFlagsRepoProvider.overrideWithValue(flags),
      graphQLClientProvider.overrideWithValue(UnansweredGraphQLClient()),
      viewableObjectServiceProvider.overrideWith(
        (ref) => ViewableObjectService(
          router: KaiselRouter<AppRoute>(initial: const HomeScreenRoute()),
        ),
      ),
    ]);
  });

  tearDown(() async {
    await configChanges.close();
    resetGlobalProviderContainer();
  });

  test(
    'disabled data checks remove nested conditions and ordering while retaining the rest of a saved query',
    () {
      final name = Filter(PersonFields().name, StringOperator.contains, 'مريم');
      final check = Filter(
        PersonFields().dataCheck.redirectTo(DataCheckFields().isComplete),
        BooleanOperator.is$,
        true,
      );
      final query = AdvancedQuery(
        name: 'بحث محفوظ',
        queryableType: AdvancedQueriesMetadata().person,
        logicalOperator: LogicalOperator.or,
        limit: 25,
        filters: [
          Filter(const DotField(), LogicalOperator.and, [name, check]),
          Filter(const DotField(), LogicalOperator.not, [check]),
        ],
        orderBy: [
          OrderBy(field: PersonFields().name, value: OrderByValue.desc),
          OrderBy(field: check.field),
        ],
      );

      expect(
        fields.allowedPartOfQuery(query),
        query.copyWith(
          filters: [
            Filter(const DotField(), LogicalOperator.and, [name]),
          ],
          orderBy: [query.orderBy.first],
        ),
      );
    },
  );

  test(
    'turning off data checks removes existing conditions before publishing the new query',
    () async {
      when(() => flags.enableDataChecks).thenReturn(true);
      final controller = AdvancedSearchController(
        analyticsService: AnalyticsService([], FakeLoggingService()),
        queryableFields: fields,
        configChanges: configChanges.stream,
      );
      addTearDown(controller.dispose);
      final check = PersonFields().dataCheck.redirectTo(
        DataCheckFields().isComplete,
      );
      controller.changeQuery(
        AdvancedQuery(
          queryableType: AdvancedQueriesMetadata().person,
          filters: [Filter(check, BooleanOperator.is$, true)],
          orderBy: [OrderBy(field: check)],
        ),
      );
      final nextQuery = controller.queryStream.skip(1).first;

      when(() => flags.enableDataChecks).thenReturn(false);
      configChanges.add(null);

      expect(
        await nextQuery,
        controller.query.copyWith(filters: [], orderBy: []),
      );
      expect(controller.query.filters, isEmpty);
      expect(controller.query.orderBy, isEmpty);
    },
  );

  test(
    'config changes publish enabled choices even when selected conditions remain unchanged',
    () async {
      final controller = AdvancedSearchController(
        analyticsService: AnalyticsService([], FakeLoggingService()),
        queryableFields: fields,
        configChanges: configChanges.stream,
      );
      addTearDown(controller.dispose);
      final nextQuery = controller.queryStream.skip(1).first;

      when(() => flags.enableDataChecks).thenReturn(true);
      configChanges.add(null);

      final query = await nextQuery;
      expect(
        fields.filterableOf(query.queryableType),
        contains(PersonFields().dataCheck),
      );
    },
  );

  test(
    'data check child fields and redirected fields are disabled when data checks are off',
    () {
      final redirect = PersonFields().dataCheck.redirectTo(
        DataCheckFields().isComplete,
      );

      expect(fields.filterableOf(AdvancedQueriesMetadata().dataCheck), isEmpty);
      expect(
        fields.orderableOf(AdvancedQueriesMetadata().person),
        isNot(contains(PersonFields().dataCheck)),
      );
      expect(fields.allows(redirect), isFalse);
    },
  );
  testWidgets(
    'an open RTL arrangement sheet drops disabled sort and second-line fields after a config change',
    (tester) async {
      when(() => flags.enableDataChecks).thenReturn(true);
      final nameOrder = OrderBy(field: PersonFields().name);
      const openButton = ValueKey(#openButton);
      final checkField = PersonFields().dataCheck.redirectTo(
        DataCheckFields().isComplete,
      );
      ListArrangement? saved;
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: Builder(
                  builder: (context) => Scaffold(
                    body: TextButton(
                      key: openButton,
                      onPressed: () async =>
                          saved = await ListArrangementSheet.show(
                            context,
                            queryableType: AdvancedQueriesMetadata().person,
                            initialArrangement: ListArrangement(
                              orderBy: [
                                nameOrder,
                                OrderBy(field: checkField),
                              ],
                              secondLineField: checkField,
                            ),
                          ),
                      child: const Text('open'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(openButton));
      await tester.pumpAndSettle();
      expect(find.byType(OrderByWidget), findsNWidgets(2));

      when(() => flags.enableDataChecks).thenReturn(false);
      configChanges.add(null);
      await tester.pump();
      await tester.tap(find.byKey(ListArrangementSheetKeys.save));
      await tester.pumpAndSettle();

      expect(saved, ListArrangement(orderBy: [nameOrder]));
      expect(tester.takeException(), isNull);
    },
  );
}
