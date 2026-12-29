import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:rxdart_ext/single.dart';

import '../../material_ui_test_app.dart';
import 'services_hierarchy_list_test.mocks.dart';

@GenerateNiceMocks(
  [
    MockSpec<PaginatableStreamBase<Service>>(),
    MockSpec<ImageUrlCacheService>(),
    MockSpec<UserPreferencesService>(),
  ],
)
void main() {
  setUp(_setUp);

  tearDown(resetGlobalProviderContainer);

  Key builtFor(String name) => ValueKey((#builtFor, name));

  testWidgets(
    'ServicesHierarchyList => Hierachy Expansion',
    (tester) async {
      final mock = _createPaginatableStreamMock();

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

      expect(find.text('Class 1'), findsNothing);
      expect(find.text('Class 2'), findsNothing);
      expect(find.text('Group 1'), findsNothing);
      expect(find.text('Group 2'), findsNothing);
      expect(find.text('First Primary'), findsNothing);

      await tester.tap(find.text('Service 1'));
      await tester.pumpAndSettle();

      expect(find.text('Class 1'), findsNothing);
      expect(find.text('Class 2'), findsNothing);
      expect(find.text('Group 1'), findsOneWidget);
      expect(find.text('Group 2'), findsOneWidget);
      expect(find.text('First Primary'), findsOneWidget);

      await tester.tap(find.text('Service 1'));
      await tester.pumpAndSettle();

      expect(find.text('Class 1'), findsNothing);
      expect(find.text('Class 2'), findsNothing);
      expect(find.text('Group 1'), findsNothing);
      expect(find.text('Group 2'), findsNothing);
      expect(find.text('First Primary'), findsNothing);

      await tester.tap(find.text('Service 2'));
      await tester.pumpAndSettle();

      expect(find.text('Class 1'), findsOneWidget);
      expect(find.text('Class 2'), findsNothing);
      expect(find.text('Group 1'), findsOneWidget);
      expect(find.text('Group 2'), findsOneWidget);
      expect(find.text('First Primary'), findsNothing);

      // Dispose the main widget:
      await tester.pumpWidget(Container());

      unawaited(viewableObjectListController.dispose());
    },
  );

  testWidgets(
    'ServicesHierarchyList => Hierachy Expansion => custom builders',
    (tester) async {
      final mock = _createPaginatableStreamMock();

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

MockPaginatableStreamBase _createPaginatableStreamMock() {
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
          [
            Service(
              id: 'id',
              name: 'Service 1',
              classes: [
                Class(
                  id: 'id',
                  name: 'Class 1',
                  studyYear: StudyYear(order: 1, name: 'First Primary'),
                ),
                Class(
                  id: 'id',
                  name: 'Class 2',
                  studyYear: StudyYear(order: 1, name: 'First Primary'),
                ),
              ],
              groups: const [
                Group(id: 'id', name: 'Group 1'),
                Group(id: 'id', name: 'Group 2'),
              ],
            ),
            Service(
              id: 'id',
              name: 'Service 2',
              classes: [
                Class(
                  id: 'id',
                  name: 'Class 1',
                  studyYear: StudyYear(order: 1, name: 'First Primary'),
                ),
              ],
              groups: const [
                Group(id: 'id', name: 'Group 1'),
                Group(id: 'id', name: 'Group 2'),
              ],
            ),
          ],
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
