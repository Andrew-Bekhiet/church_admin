import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream_response.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/bulk_action.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/bulk_actions_registry.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/selection/list_selection_bar.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/selection/selection_aware_app_bar.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/selection/selection_aware_persistent_header_delegate.dart';
import 'package:church_admin/src/features/bulk_actions/utils/bulk_actions_phrases.dart';
import 'package:church_admin/src/features/data_entry/application/list_selection/list_selection_cubit.dart';
import 'package:church_admin/src/features/data_entry/application/list_selection/list_selection_state.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:church_admin/src/features/data_entry/presentation/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/list_selection_host.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
