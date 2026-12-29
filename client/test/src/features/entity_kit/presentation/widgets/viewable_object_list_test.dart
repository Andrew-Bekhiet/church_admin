import 'dart:async';

import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/router/viewable_object_service.dart';
import 'package:church_admin/src/features/entity_kit/application/image_url_cache_service.dart';
import 'package:church_admin/src/features/entity_kit/application/list_selection/list_selection_cubit.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list_item.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../material_ui_test_app.dart';
import '../../../../shown_texts.dart';
import '../../../../test_provider_scope.dart';
import 'viewable_object_list_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<PaginatableStreamBase>(),
  MockSpec<ViewableObjectService>(),
  MockSpec<ImageUrlCacheService>(),
])
void main() {
  final person1 = Person(id: 'id1', name: 'name1');
  final person2 = Person(id: 'id2', name: 'name2');
  final person3 = Person(id: 'id3', name: 'name3');

  void expectItemShown(WidgetTester tester, Person person) => expect(
    tester.textIn(find.byKey(ViewableObjectWidgetKeys.titleFor(person.id))),
    person.name,
  );

  setUp(_setUp);
  tearDown(resetGlobalProviderContainer);

  testWidgets(
    'Viewable Object List => Loading items',
    (tester) async {
      final isLoading = BehaviorSubject.seeded(true);

      final objectsStream = BehaviorSubject<List<Person>>.seeded([]);
      addTearDown(objectsStream.close);

      final controller = ViewableObjectListController(
        objectsPaginatableStream: _createMockPaginatableStream(
          isLoading,
          objectsStream,
        ),
      );

      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: ViewableObjectList(objectsController: controller),
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(ViewableObjectListKeys.emptyMessage), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(CustomScrollView), findsNothing);
      expect(find.byType(ViewableObjectListItem<Person>), findsNothing);

      isLoading.add(false);

      await tester.pumpAndSettle();

      expect(
        tester.textIn(find.byKey(ViewableObjectListKeys.emptyMessage)),
        'لا يوجد بيانات',
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(CustomScrollView), findsNothing);
      expect(find.byType(ViewableObjectListItem<Person>), findsNothing);

      objectsStream.add([
        person1,
        person2,
      ]);

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(CustomScrollView), findsOneWidget);
      expect(find.byType(ViewableObjectListItem<Person>), findsNWidgets(2));

      expectItemShown(tester, person1);
      expectItemShown(tester, person2);

      objectsStream.add([
        person1,
        person2,
        person3,
      ]);

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(CustomScrollView), findsOneWidget);
      expect(find.byType(ViewableObjectListItem<Person>), findsNWidgets(3));

      expectItemShown(tester, person1);
      expectItemShown(tester, person2);
      expectItemShown(tester, person3);

      unawaited(controller.dispose());
    },
  );

  testWidgets(
    'Viewable Object List => Selecting items',
    (tester) async {
      final objectsStream = BehaviorSubject<List<Person>>.seeded([
        person1,
        person2,
        person3,
      ]);
      addTearDown(objectsStream.close);

      final selection = ListSelectionCubit()..selectAll(const []);
      addTearDown(selection.close);
      final controller = ViewableObjectListController(
        objectsPaginatableStream: _createMockPaginatableStream(
          BehaviorSubject.seeded(false),
          objectsStream,
        ),
      );

      await tester.pumpWidget(
        MaterialUiTestApp(
          child: ViewableObjectList(
            objectsController: controller,
            selection: selection,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expectItemShown(tester, person1);
      expectItemShown(tester, person2);
      expectItemShown(tester, person3);

      selection.select(Person(id: 'id1', name: ''));
      await tester.pumpAndSettle();
      expectSelectedAndUnselectedItems(1, 2);

      selection.select(Person(id: 'id2', name: ''));
      await tester.pumpAndSettle();
      expectSelectedAndUnselectedItems(2, 1);

      selection.select(Person(id: 'id3', name: ''));
      await tester.pumpAndSettle();
      expectSelectedAndUnselectedItems(3, 0);

      selection.toggle(Person(id: 'id1', name: ''));
      await tester.pumpAndSettle();
      expectSelectedAndUnselectedItems(2, 1);

      selection.deselectAll(objectsStream.value);
      await tester.pumpAndSettle();
      expectSelectedAndUnselectedItems(0, 3);

      selection.endUnlessAlwaysActive();
      await tester.pumpAndSettle();
      expect(find.byType(Checkbox), findsNothing);

      unawaited(controller.dispose());
    },
  );

  testWidgets(
    'Viewable Object List => Filtering items',
    (tester) async {
      final objectsStream = BehaviorSubject<List<Person>>.seeded([
        person1,
        person2,
        person3,
      ]);

      final filterStream = BehaviorSubject.seeded('');

      final controller = ViewableObjectListController(
        objectsPaginatableStream: _createMockPaginatableStream(
          BehaviorSubject.seeded(false),
          objectsStream,
        ),
        filterStream: filterStream,
      );

      await tester.pumpWidget(
        MaterialUiTestApp(
          child: ViewableObjectList(objectsController: controller),
        ),
      );

      await tester.pumpAndSettle();

      expectItemShown(tester, person1);
      expectItemShown(tester, person2);
      expectItemShown(tester, person3);

      filterStream.add('name1');
      await tester.pumpAndSettle();
      expect(
        find.byType(ViewableObjectListItem<Person>),
        findsOneWidget,
      );

      filterStream.add('name2');
      await tester.pumpAndSettle();
      expect(
        find.byType(ViewableObjectListItem<Person>),
        findsOneWidget,
      );

      filterStream.add('name');
      await tester.pumpAndSettle();
      expect(
        find.byType(ViewableObjectListItem<Person>),
        findsNWidgets(3),
      );

      await filterStream.close();
      unawaited(controller.dispose());
    },
  );

  testWidgets(
    'Viewable Object List => Auto Pagination',
    (tester) async {
      const limit = 8;
      final firstPage = [
        for (var i = 1; i <= limit; i++) Person(id: 'id$i', name: 'name$i'),
      ];
      final secondPage = [
        ...firstPage,
        for (var i = limit + 1; i <= limit * 2; i++)
          Person(id: 'id$i', name: 'name$i'),
      ];
      final objectsStream = BehaviorSubject.seeded(firstPage);
      addTearDown(objectsStream.close);

      final paginatableStream = _createMockPaginatableStream(
        BehaviorSubject.seeded(false),
        objectsStream,
        limit: limit,
      );
      when(paginatableStream.hasMore).thenReturn(true);
      when(
        paginatableStream.listenToNextPage(),
      ).thenAnswer((_) async => objectsStream.add(secondPage));

      final controller = ViewableObjectListController(
        objectsPaginatableStream: paginatableStream,
      );

      await tester.pumpWidget(
        MaterialUiTestApp(
          child: ViewableObjectList(objectsController: controller),
        ),
      );
      await tester.pumpAndSettle();
      final lastSecondPageItem = find.byKey(
        ViewableObjectWidgetKeys.titleFor(secondPage.last.id),
      );

      await tester.drag(
        find.byType(ViewableObjectList<Person>),
        const Offset(0, -20000),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(lastSecondPageItem, 500);

      expect(lastSecondPageItem, findsOneWidget);

      unawaited(controller.dispose());
    },
  );
}

void expectSelectedAndUnselectedItems(int nSelected, int nUnselected) {
  expect(
    find.descendant(
      of: find.byType(ViewableObjectListItem<Person>),
      matching: find.byWidgetPredicate(
        (widget) => widget is Checkbox && (widget.value ?? false),
      ),
    ),
    findsNWidgets(nSelected),
  );
  expect(
    find.descendant(
      of: find.byType(ViewableObjectListItem<Person>),
      matching: find.byWidgetPredicate(
        (widget) => widget is Checkbox && !(widget.value ?? false),
      ),
    ),
    findsNWidgets(nUnselected),
  );
}

MockPaginatableStreamBase<Person> _createMockPaginatableStream(
  BehaviorSubject<bool> isLoadingStream,
  BehaviorSubject<List<Person>> objectsStream, {
  int limit = 3,
}) {
  final paginatableStream = MockPaginatableStreamBase<Person>();
  when(paginatableStream.pageSize).thenReturn(limit);
  when(paginatableStream.isLoading).thenAnswer((_) => isLoadingStream.value);
  when(paginatableStream.onLoadingChanged).thenAnswer((_) => isLoadingStream);
  when(
    paginatableStream.listen(
      captureAny,
      onDone: captureAnyNamed('onDone'),
      onError: captureAnyNamed('onError'),
      cancelOnError: captureAnyNamed('cancelOnError'),
    ),
  ).thenAnswer(
    (i) => objectsStream.stream.listen(
      i.positionalArguments.first,
      onDone: i.namedArguments[#onDone],
      onError: i.namedArguments[#onError],
      cancelOnError: i.namedArguments[#cancelOnError],
    ),
  );
  when(paginatableStream.currentItems).thenAnswer((_) => objectsStream.value);

  return paginatableStream;
}

void _setUp() {
  final overrides = [
    _setUpViewableObjectService(),
    _setUpImageUrlCacheService(),
  ];

  initGlobalProviderContainer(overrides);
}

Override _setUpViewableObjectService() {
  provideDummy<IconData>(Symbols.person);

  final viewableObjectService = MockViewableObjectService();

  when(
    viewableObjectService.getDefaultIconFor<Person>(any),
  ).thenReturn(Symbols.person);

  return viewableObjectServiceProvider.overrideWithValue(viewableObjectService);
}

Override _setUpImageUrlCacheService() {
  return imageUrlCacheServiceProvider.overrideWithValue(
    MockImageUrlCacheService(),
  );
}
