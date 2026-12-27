import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../../fakes/fake_logging_service.dart';
import '../../../../../fakes/mock_viewable_object_service.dart';
import '../../../../../fakes/recording_analytics_provider.dart';
import '../../../../../utils.dart';
import '../../../support/selection_aware_app_bar_harness.dart';

void main() {
  final harness = SelectionAwareAppBarHarness();

  setUp(harness.setUp);

  tearDown(defaultTearDown);

  harness.testScreen(
    'a screen shows its own app bar while nothing is selected',
    (
      tester,
    ) async {
      await harness.pumpScreenListing(tester, harness.persons);

      expect(
        find.byKey(SelectionAwareAppBarTestKeys.screenTitle),
        findsOneWidget,
      );
      expect(find.byKey(ListSelectionBarKeys.bar), findsNothing);
    },
  );

  harness.testScreen(
    'long-pressing an item replaces the app bar with the selected count',
    (tester) async {
      await harness.pumpScreenListing(tester, harness.persons);

      await tester.longPress(
        find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[1].id)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(SelectionAwareAppBarTestKeys.screenTitle),
        findsNothing,
      );
      expect(
        harness.selectedCount(tester),
        BulkActionsPhrases.selectedInWords(2),
      );
    },
  );

  harness.testScreen(
    'long-pressing an item replaces a pinned tabs header with the count',
    (
      tester,
    ) async {
      await harness.pumpScreenListing(
        tester,
        harness.persons,
        hasPinnedTabsHeader: true,
      );
      expect(
        find.byKey(SelectionAwareAppBarTestKeys.tabsHeader),
        findsOneWidget,
      );

      await tester.longPress(
        find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(SelectionAwareAppBarTestKeys.tabsHeader), findsNothing);
      expect(
        harness.selectedCount(tester),
        BulkActionsPhrases.selectedInWords(1),
      );
      expect(
        find.byKey(SelectionAwareAppBarTestKeys.screenTitle),
        findsOneWidget,
      );
    },
  );

  harness.testScreen(
    'ending the selection brings back the pinned tabs header',
    (
      tester,
    ) async {
      await harness.pumpScreenListing(
        tester,
        harness.persons,
        hasPinnedTabsHeader: true,
      );

      await tester.longPress(
        find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ListSelectionBarKeys.closeButton));
      await tester.pumpAndSettle();

      expect(
        find.byKey(SelectionAwareAppBarTestKeys.tabsHeader),
        findsOneWidget,
      );
      expect(find.byKey(ListSelectionBarKeys.bar), findsNothing);
    },
  );

  harness.testScreen('closing the selection bar ends the selection', (
    tester,
  ) async {
    await harness.pumpScreenListing(tester, harness.persons);

    await tester.longPress(
      find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ListSelectionBarKeys.closeButton));
    await tester.pumpAndSettle();

    expect(
      find.byKey(SelectionAwareAppBarTestKeys.screenTitle),
      findsOneWidget,
    );
    expect(find.byKey(ListSelectionBarKeys.bar), findsNothing);
    expect(
      tester.widget<ListTile>(
        find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
      ),
      isA<ListTile>().having((t) => t.selected, 'selected', isFalse),
    );
  });

  harness.testScreen('going back while selecting ends the selection', (
    tester,
  ) async {
    await harness.pumpScreenListing(
      tester,
      harness.persons,
      isPushedOverAnotherScreen: true,
    );
    await tester.longPress(
      find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
    );
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(harness.selection.state, const ListSelectionInactive());
    expect(
      find.byKey(SelectionAwareAppBarTestKeys.screenTitle),
      findsOneWidget,
    );
  });

  harness.testScreen(
    'going back without a selection leaves the screen',
    (
      tester,
    ) async {
      await harness.pumpScreenListing(
        tester,
        harness.persons,
        isPushedOverAnotherScreen: true,
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(
        find.byKey(SelectionAwareAppBarTestKeys.previousScreen),
        findsOneWidget,
      );
    },
  );

  harness.testScreen('select all selects every loaded item', (tester) async {
    await harness.pumpScreenListing(tester, harness.persons);

    await tester.longPress(
      find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ListSelectionBarKeys.selectAllButton));
    await tester.pumpAndSettle();

    expect(harness.selection.state.selected, unorderedEquals(harness.persons));
  });

  harness.testScreen(
    'select all clears the selection when all are selected',
    (
      tester,
    ) async {
      await harness.pumpScreenListing(tester, harness.persons);

      await tester.longPress(
        find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ListSelectionBarKeys.selectAllButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ListSelectionBarKeys.selectAllButton));
      await tester.pumpAndSettle();

      expect(harness.selection.state, isA<ListSelectionActive>());
      expect(harness.selection.state.selected, isEmpty);
    },
  );

  harness.testScreen('select none keeps the selected items a search hides', (
    tester,
  ) async {
    final search = BehaviorSubject<String?>.seeded(null);
    addTearDown(search.close);
    await harness.pumpScreenListing(tester, harness.persons, search: search);

    await tester.longPress(
      find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ListSelectionBarKeys.selectAllButton));
    await tester.pumpAndSettle();
    search.add(harness.persons[0].name);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ListSelectionBarKeys.selectAllButton));
    await tester.pumpAndSettle();

    expect(
      harness.selection.state.selected,
      unorderedEquals(harness.persons.skip(1)),
    );
  });

  harness.testScreen('select all selects the items a search newly shows', (
    tester,
  ) async {
    final search = BehaviorSubject<String?>.seeded(harness.persons[0].name);
    addTearDown(search.close);
    await harness.pumpScreenListing(tester, harness.persons, search: search);

    await tester.longPress(
      find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
    );
    await tester.pumpAndSettle();
    search.add(null);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ListSelectionBarKeys.selectAllButton));
    await tester.pumpAndSettle();

    expect(harness.selection.state.selected, unorderedEquals(harness.persons));
  });

  harness.testScreen('a bulk action gets the selected items in list order', (
    tester,
  ) async {
    await harness.pumpScreenListing(tester, harness.persons);

    await tester.longPress(
      find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[2].id)),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        ListSelectionBarKeys.actionButtonFor(const ShowNamesBulkAction()),
      ),
    );
    await tester.pumpAndSettle();

    expect(harness.shownNames(tester), 'مينا، بيتر');
  });

  harness.testScreen(
    'a bulk action gets a refreshed item once, not also its stale copy',
    (tester) async {
      await harness.pumpScreenListing(tester, harness.persons);

      harness.selection.startSelectingWith(
        Person(id: harness.persons[0].id, name: 'اسم قديم'),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(
          ListSelectionBarKeys.actionButtonFor(const ShowNamesBulkAction()),
        ),
      );
      await tester.pumpAndSettle();

      expect(harness.shownNames(tester), harness.persons[0].name);
    },
  );

  harness.testScreen(
    'starting a selection with a long-press tracks it',
    (
      tester,
    ) async {
      await harness.pumpScreenListing(tester, harness.persons);

      await tester.longPress(
        find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
      );
      await tester.pumpAndSettle();

      expect(
        harness.analytics.trackedEventsOf<ListMultiSelectOpen>().map(
          (e) => e.name,
        ),
        ['list:multi_select_open'],
      );
    },
  );

  harness.testScreen(
    'running a bulk action tracks which action ran on how many',
    (
      tester,
    ) async {
      await harness.pumpScreenListing(tester, harness.persons);

      await tester.longPress(
        find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(
          ListSelectionBarKeys.actionButtonFor(const ShowNamesBulkAction()),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        harness.analytics.trackedEventsOf<BulkActionInvoke>().map(
          (e) => e.properties,
        ),
        [
          {
            'action': 'show_names',
            'entity_type': 'person',
            'selected_count': 1,
          },
        ],
      );
      expect(
        harness.analytics.trackedEventsOf<BulkActionInvoke>().map(
          (e) => e.name,
        ),
        ['bulk_action:invoke'],
      );
    },
  );

  harness.testScreen(
    'a bulk action runs only on the selected items of its type',
    (
      tester,
    ) async {
      const family = Family(id: 'f1', name: 'عائلة');
      await harness.pumpScreenListing<ViewableWithID>(tester, [
        family,
        ...harness.persons,
      ]);

      await tester.longPress(
        find.byKey(SelectionAwareAppBarTestKeys.itemFor(family.id)),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[1].id)),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(
          ListSelectionBarKeys.actionButtonFor(const ShowNamesBulkAction()),
        ),
      );
      await tester.pumpAndSettle();

      expect(harness.shownNames(tester), harness.persons[1].name);
      expect(
        harness.analytics.trackedEventsOf<BulkActionInvoke>().single.properties,
        containsPair('selected_count', 1),
      );
    },
  );

  harness.testScreen('a bulk action that throws before starting is logged', (
    tester,
  ) async {
    await harness.pumpScreenListing(tester, [
      const Group(id: 'g1', name: 'مجموعة'),
    ]);

    await tester.longPress(
      find.byKey(SelectionAwareAppBarTestKeys.itemFor('g1')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        ListSelectionBarKeys.actionButtonFor(const RejectingBulkAction()),
      ),
    );
    await tester.pumpAndSettle();

    expect(harness.logging.reportedErrors.map((record) => record.message), [
      'Bulk action reject failed',
    ]);
  });

  harness.testScreen('the bulk actions are disabled while one is running', (
    tester,
  ) async {
    await harness.pumpScreenListing(tester, harness.persons);

    await tester.longPress(
      find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(
        ListSelectionBarKeys.actionButtonFor(const ShowNamesBulkAction()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<IconButton>(
            find.byKey(
              ListSelectionBarKeys.actionButtonFor(const ShowNamesBulkAction()),
            ),
          )
          .onPressed,
      isNull,
    );
  });

  harness.testScreen(
    'a selection without items of an action type offers none',
    (
      tester,
    ) async {
      await harness.pumpScreenListing(tester, [
        const Family(id: 'f1', name: 'عائلة'),
      ]);

      await tester.longPress(
        find.byKey(SelectionAwareAppBarTestKeys.itemFor('f1')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(ListSelectionBarKeys.bar), findsOneWidget);
      expect(
        find.byKey(
          ListSelectionBarKeys.actionButtonFor(const ShowNamesBulkAction()),
        ),
        findsNothing,
      );
    },
  );

  testWidgets('starting a selection in a second list ends the first', (
    tester,
  ) async {
    final firstSelection = ListSelectionCubit();
    final secondSelection = ListSelectionCubit();
    final firstList = ViewableObjectListController<Person>(
      objectsPaginatableStream: PaginatableStream.simple(
        factory: (_) =>
            Stream.value(PaginatableStreamResponse(data: harness.persons)),
      ),
    );
    final secondList = ViewableObjectListController<Family>(
      objectsPaginatableStream: PaginatableStream.simple(
        factory: (_) => Stream.value(
          const PaginatableStreamResponse(
            data: [Family(id: 'f1', name: 'عائلة')],
          ),
        ),
      ),
    );
    Widget tileOf(ViewableWithID item, ViewableObjectWidgetConfig? config) =>
        ListTile(
          key: SelectionAwareAppBarTestKeys.itemFor(item.id),
          title: Text(item.name),
          onLongPress: () => config?.onLongPress?.call(item),
        );

    await tester.pumpWidget(
      MaterialApp(
        home: ListSelectionHost(
          child: Scaffold(
            appBar: SelectionAwareAppBar(
              child: AppBar(
                title: const Text(
                  SelectionAwareAppBarHarness.screenTitle,
                  key: SelectionAwareAppBarTestKeys.screenTitle,
                ),
              ),
            ),
            body: Column(
              children: [
                Expanded(
                  child: ViewableObjectList<Person>(
                    objectsController: firstList,
                    selection: firstSelection,
                    itemsExpandable: true,
                    itemBuilder: (context, item, config) =>
                        tileOf(item, config),
                  ),
                ),
                Expanded(
                  child: ViewableObjectList<Family>(
                    objectsController: secondList,
                    selection: secondSelection,
                    itemsExpandable: true,
                    itemBuilder: (context, item, config) =>
                        tileOf(item, config),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(
      find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
    );
    await tester.pumpAndSettle();
    await tester.longPress(
      find.byKey(SelectionAwareAppBarTestKeys.itemFor('f1')),
    );
    await tester.pumpAndSettle();

    expect(firstSelection.state, const ListSelectionInactive());
    expect(secondSelection.state, isA<ListSelectionActive>());
    expect(
      harness.selectedCount(tester),
      BulkActionsPhrases.selectedInWords(1),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    for (final selection in [firstSelection, secondSelection]) {
      unawaited(selection.close());
    }
    unawaited(firstList.dispose());
    unawaited(secondList.dispose());
  });

  testWidgets(
    'the selection bar leaves with the list that was selecting',
    (
      tester,
    ) async {
      final list = ViewableObjectListController<Person>(
        objectsPaginatableStream: PaginatableStream.simple(
          factory: (_) =>
              Stream.value(PaginatableStreamResponse(data: harness.persons)),
        ),
      );
      Widget screenWith(Widget body) => MaterialApp(
        home: ListSelectionHost(
          child: Scaffold(
            appBar: SelectionAwareAppBar(
              child: AppBar(
                title: const Text(
                  SelectionAwareAppBarHarness.screenTitle,
                  key: SelectionAwareAppBarTestKeys.screenTitle,
                ),
              ),
            ),
            body: body,
          ),
        ),
      );

      await tester.pumpWidget(
        screenWith(
          ViewableObjectList<Person>(
            objectsController: list,
            itemsExpandable: true,
            itemBuilder: (context, item, config) => ListTile(
              key: SelectionAwareAppBarTestKeys.itemFor(item.id),
              title: Text(item.name),
              onLongPress: () => config?.onLongPress?.call(item),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.longPress(
        find.byKey(SelectionAwareAppBarTestKeys.itemFor(harness.persons[0].id)),
      );
      await tester.pumpAndSettle();
      await tester.pumpWidget(screenWith(const SizedBox.shrink()));
      await tester.pumpAndSettle();

      expect(find.byKey(ListSelectionBarKeys.bar), findsNothing);
      expect(
        find.byKey(SelectionAwareAppBarTestKeys.screenTitle),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      unawaited(list.dispose());
    },
  );
}
