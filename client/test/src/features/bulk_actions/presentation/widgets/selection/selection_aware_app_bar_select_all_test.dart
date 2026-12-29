import 'package:church_admin/src/features/bulk_actions/presentation/widgets/selection/list_selection_bar.dart';
import 'package:church_admin/src/features/data_entry/application/list_selection/list_selection_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../../utils.dart';
import '../../../support/selection_aware_app_bar_harness.dart';

void main() {
  final harness = SelectionAwareAppBarHarness();

  setUp(harness.setUp);

  tearDown(defaultTearDown);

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
}
