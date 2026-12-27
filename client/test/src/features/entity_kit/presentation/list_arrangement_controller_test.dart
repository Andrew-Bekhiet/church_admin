import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/features/advanced_search/application/advanced_queries_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/arrangement_second_line_section.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/field_path_picker.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/list_arrangement_sheet.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/entity_kit/presentation/list_arrangement_controller.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:church_admin/src/features/settings/domain/order_by_preference_key.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_box.dart';
import '../../../fakes/fake_feature_flags_repo.dart';
import '../../../fakes/unanswered_graphql_client.dart';
import '../../../material_ui_test_app.dart';

class MockDatabaseService extends Mock implements DatabaseService {}

class MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  late ProviderContainer container;

  TestWidgetsFlutterBinding.ensureInitialized();

  final person = AdvancedQueriesMetadata().person;
  final fields = PersonFields();
  const editKey = ValueKey(#editArrangement);

  List<OrderBy> byName() => [OrderBy(field: fields.name)];

  late UserPreferencesService preferences;

  setUp(() {
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenReturn(null);

    preferences = UserPreferencesService(
      box: FakeSyncKVStore(),
      databaseService: MockDatabaseService(),
      authBloc: authBloc,
      loggingService: container.read(loggingServiceProvider),
    );

    container = initGlobalProviderContainer([
      userPreferencesServiceProvider.overrideWithValue(preferences),
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
      graphQLClientProvider.overrideWithValue(UnansweredGraphQLClient()),
      viewableObjectServiceProvider.overrideWith(
        (ref) => ViewableObjectService(
          router: KaiselRouter<AppRoute>(initial: const HomeScreenRoute()),
        ),
      ),
    ]);
  });

  tearDown(resetGlobalProviderContainer);

  ListArrangementController createController() {
    final controller = ListArrangementController(
      preferences: preferences,
      type: person,
      defaultOrderBy: byName,
    );
    addTearDown(controller.dispose);

    return controller;
  }

  Future<void> openSheetFor(
    WidgetTester tester,
    ListArrangementController controller,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: editKey,
              onPressed: () => controller.edit(context),
              child: const Text('edit'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(editKey));
    await tester.pumpAndSettle();
  }

  Future<void> chooseSecondLine(
    WidgetTester tester,
    FieldMetadata field,
  ) async {
    await tester.tap(
      find.byKey(ArrangementSecondLineSectionKeys.chooseSecondLine),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(ArrangementSecondLineSection),
        matching: find.byType(DropdownButtonFormField<FieldMetadata>),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(FieldPathPickerKeys.optionFor(field)).last);
    await tester.pumpAndSettle();
  }

  Future<void> tapSheetButton(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  group('ListArrangementController =>', () {
    test(
      'a list nobody arranged yet uses the default sort and no second line',
      () {
        final controller = createController();

        expect(controller.value.orderBy, byName());
        expect(controller.value.secondLineField, isNull);
      },
    );

    test(
      'a list whose user saved a second line starts with that second line',
      () async {
        await preferences.setLastSecondLineFieldFor(
          OrderByPreferenceKey(type: person),
          fields.birthdate,
        );

        final controller = createController();

        expect(controller.value.secondLineField, fields.birthdate);
      },
    );

    test(
      'second lines saved for the service context do not leak into the plain list',
      () async {
        await preferences.setLastSecondLineFieldFor(
          OrderByPreferenceKey(type: person, inServiceContext: true),
          fields.birthdate,
        );

        final controller = createController();

        expect(controller.value.secondLineField, isNull);
      },
    );

    testWidgets(
      'saving a second line through the sheet announces it on the streams',
      (
        tester,
      ) async {
        final controller = createController();
        final announced = <FieldMetadata?>[];
        final subscription = controller.secondLineFieldStream.listen(
          announced.add,
        );
        addTearDown(subscription.cancel);
        await openSheetFor(tester, controller);

        await chooseSecondLine(tester, fields.birthdate);
        await tapSheetButton(tester, ListArrangementSheetKeys.save);

        expect(announced, [null, fields.birthdate]);
        expect(controller.value.secondLineField, fields.birthdate);
      },
    );

    testWidgets('changing only the second line does not re-announce the sort', (
      tester,
    ) async {
      final controller = createController();
      final announced = <List<OrderBy>>[];
      final subscription = controller.orderByStream.listen(announced.add);
      addTearDown(subscription.cancel);
      await openSheetFor(tester, controller);

      await chooseSecondLine(tester, fields.birthdate);
      await tapSheetButton(tester, ListArrangementSheetKeys.save);

      expect(announced, [byName()]);
    });

    testWidgets(
      'a saved arrangement is what a fresh controller for the same list reads back',
      (
        tester,
      ) async {
        final controller = createController();
        await openSheetFor(tester, controller);
        await chooseSecondLine(tester, fields.birthdate);
        await tapSheetButton(tester, ListArrangementSheetKeys.save);

        final freshController = createController();

        expect(freshController.value, controller.value);
      },
    );

    testWidgets(
      'cancelling the sheet leaves the arrangement and what was saved unchanged',
      (
        tester,
      ) async {
        final controller = createController();
        final before = controller.value;
        await openSheetFor(tester, controller);
        await chooseSecondLine(tester, fields.birthdate);

        await tapSheetButton(tester, ListArrangementSheetKeys.cancel);

        expect(controller.value, before);
        expect(createController().value, before);
      },
    );
  });
}
