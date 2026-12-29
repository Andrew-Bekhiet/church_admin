import 'dart:async';

import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/features/entity_kit/application/image_url_cache_service.dart';
import 'package:church_admin/src/features/entity_kit/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/service_hierarchy_classes.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/service_hierarchy_tile.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/services_hierarchy_list.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:rxdart_ext/single.dart';

import '../../../../material_ui_test_app.dart';
import '../../../../shown_texts.dart';
import 'services_hierarchy_list_test.mocks.dart';

@GenerateNiceMocks(
  [
    MockSpec<PaginatableStreamBase<Service>>(),
    MockSpec<ImageUrlCacheService>(),
    MockSpec<UserPreferencesService>(),
  ],
)
void main() {
  final firstPrimary = StudyYear(order: 1, name: 'First Primary');
  final class1 = Class(id: 'class-1', name: 'Class 1', studyYear: firstPrimary);
  final class2 = Class(id: 'class-2', name: 'Class 2', studyYear: firstPrimary);
  final class3 = Class(id: 'class-3', name: 'Class 1', studyYear: firstPrimary);
  const group1 = Group(id: 'group-1', name: 'Group 1');
  const group2 = Group(id: 'group-2', name: 'Group 2');
  const group3 = Group(id: 'group-3', name: 'Group 1');
  const group4 = Group(id: 'group-4', name: 'Group 2');

  final service1 = Service(
    id: 'service-1',
    name: 'Service 1',
    classes: [class1, class2],
    groups: const [group1, group2],
  );
  final service2 = Service(
    id: 'service-2',
    name: 'Service 2',
    classes: [class3],
    groups: const [group3, group4],
  );

  setUp(_setUp);

  tearDown(resetGlobalProviderContainer);

  final studyYearTitle = find.byKey(
    ServiceHierarchyClassesKeys.studyYearTitleFor(
      firstPrimary,
      class1.studyYearToOrder,
    ),
  );

  Finder titleOf(ViewableWithID object) =>
      find.byKey(ViewableObjectWidgetKeys.titleFor(object.id));

  Key builtFor(String name) => ValueKey((#builtFor, name));

  testWidgets(
    'ServicesHierarchyList => Hierachy Expansion',
    (tester) async {
      final mock = _createPaginatableStreamMock([
        service1,
        service2,
      ]);

      final viewableObjectListController = ViewableObjectListController(
        objectsPaginatableStream: mock,
      );

      await tester.pumpWidget(
        MaterialUiTestApp.withThemeAndLocale(
          child: ServicesHierarchyList(
            listController: viewableObjectListController,
          ),
        ),
      );

      expect(titleOf(class1), findsNothing);
      expect(titleOf(class2), findsNothing);
      expect(titleOf(group1), findsNothing);
      expect(titleOf(group2), findsNothing);
      expect(studyYearTitle, findsNothing);

      await tester.tap(
        find.byKey(ServiceHierarchyTileKeys.titleFor(service1.id)),
      );
      await tester.pumpAndSettle();

      expect(titleOf(class1), findsNothing);
      expect(titleOf(class2), findsNothing);
      expect(tester.textIn(titleOf(group1)), group1.name);
      expect(tester.textIn(titleOf(group2)), group2.name);
      expect(tester.textIn(studyYearTitle), firstPrimary.name);

      await tester.tap(
        find.byKey(ServiceHierarchyTileKeys.titleFor(service1.id)),
      );
      await tester.pumpAndSettle();

      expect(titleOf(class1), findsNothing);
      expect(titleOf(class2), findsNothing);
      expect(titleOf(group1), findsNothing);
      expect(titleOf(group2), findsNothing);
      expect(studyYearTitle, findsNothing);

      await tester.tap(
        find.byKey(ServiceHierarchyTileKeys.titleFor(service2.id)),
      );
      await tester.pumpAndSettle();

      expect(tester.textIn(titleOf(class3)), class3.name);
      expect(tester.textIn(titleOf(group3)), group3.name);
      expect(tester.textIn(titleOf(group4)), group4.name);
      expect(titleOf(class1), findsNothing);
      expect(titleOf(class2), findsNothing);
      expect(titleOf(group1), findsNothing);
      expect(titleOf(group2), findsNothing);
      expect(studyYearTitle, findsNothing);

      // Dispose the main widget:
      await tester.pumpWidget(Container());

      unawaited(viewableObjectListController.dispose());
    },
  );

  testWidgets(
    'ServicesHierarchyList => Hierachy Expansion => custom builders',
    (tester) async {
      final mock = _createPaginatableStreamMock([
        service1,
        service2,
      ]);

      final viewableObjectListController = ViewableObjectListController(
        objectsPaginatableStream: mock,
      );

      await tester.pumpWidget(
        MaterialUiTestApp.withThemeAndLocale(
          child: ServicesHierarchyList(
            classBuilder:
                (
                  context, {
                  required $class,
                  required service,
                  required studyYear,
                }) => IgnorePointer(
                  child: Column(
                    key: builtFor($class.name),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ViewableObjectWidget($class),
                      ViewableObjectWidget(service),
                      if (studyYear != null) ViewableObjectWidget(studyYear),
                    ],
                  ),
                ),
            groupBuilder: (p0, {required group, required service}) =>
                IgnorePointer(
                  child: Column(
                    key: builtFor(group.name),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ViewableObjectWidget(group),
                      ViewableObjectWidget(service),
                    ],
                  ),
                ),
            serviceTrailingBuilder:
                (
                  context,
                  service, {
                  onLongPress,
                  onTap,
                  subtitle,
                  trailing,
                }) => Icon(
                  Symbols.ac_unit,
                  key: builtFor(service.name),
                ),
            studyYearBuilder: (p0, {required service, required studyYear}) =>
                IgnorePointer(
                  child: Column(
                    key: builtFor(studyYear.name),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ViewableObjectWidget(service),
                      ViewableObjectWidget(studyYear),
                    ],
                  ),
                ),
            listController: viewableObjectListController,
          ),
        ),
      );

      expect(find.byKey(builtFor('Class 1')), findsNothing);
      expect(find.byKey(builtFor('Group 1')), findsNothing);
      expect(find.byKey(builtFor('Group 2')), findsNothing);
      expect(find.byKey(builtFor('First Primary')), findsNothing);

      await tester.tap(find.byKey(builtFor('Service 1')));
      await tester.pumpAndSettle();

      expect(find.byKey(builtFor('First Primary')), findsOneWidget);
      expect(find.byKey(builtFor('Group 1')), findsOneWidget);
      expect(find.byKey(builtFor('Group 2')), findsOneWidget);

      await tester.tap(find.byKey(builtFor('Service 1')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(builtFor('Service 2')));
      await tester.pumpAndSettle();

      expect(find.byKey(builtFor('Class 1')), findsOneWidget);
      expect(find.byKey(builtFor('Group 1')), findsOneWidget);
      expect(find.byKey(builtFor('Group 2')), findsOneWidget);

      // Dispose the main widget:
      await tester.pumpWidget(Container());
      unawaited(viewableObjectListController.dispose());
    },
  );
}

MockPaginatableStreamBase _createPaginatableStreamMock(List<Service> services) {
  final mock = MockPaginatableStreamBase();

  when(mock.hasMore).thenReturn(false);
  when(mock.pageSize).thenReturn(2);
  when(
    mock.listen(
      captureAny,
      onDone: captureAnyNamed('onDone'),
      onError: captureAnyNamed('onError'),
      cancelOnError: captureAnyNamed('cancelOnError'),
    ),
  ).thenAnswer(
    (i) =>
        BehaviorSubject.seeded(
          services,
        ).listen(
          i.positionalArguments.first,
          onDone: i.namedArguments[#onDone],
          onError: i.namedArguments[#onError],
          cancelOnError: i.namedArguments[#cancelOnError],
        ),
  );
  when(
    mock.onLoadingChanged,
  ).thenAnswer((_) => Stream.value(false).shareValue());

  return mock;
}

Future<void> _setUp() async {
  final overrides = [
    await _setUpImageUrlCacheService(),
    _setUpUserPreferencesService(),
    _setUpCAViewableObjectService(),
  ];

  initGlobalProviderContainer(overrides);
}

Override _setUpUserPreferencesService() {
  return userPreferencesServiceProvider.overrideWithValue(
    MockUserPreferencesService(),
  );
}

Override _setUpCAViewableObjectService() {
  return viewableObjectServiceProvider.overrideWith(
    (ref) => ViewableObjectService(
      router: KaiselRouter<AppRoute>(initial: const HomeScreenRoute()),
    ),
  );
}

Future<Override> _setUpImageUrlCacheService() async {
  return imageUrlCacheServiceProvider.overrideWithValue(
    MockImageUrlCacheService(),
  );
}
