import 'dart:async';

import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/router/app_router.dart';
import 'package:church_admin/src/core/widgets/lazy_tab_page.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/list_arrangement_sheet.dart';
import 'package:church_admin/src/features/advanced_search/presentation/widgets/order_by_widget.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/view_object_details.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/chip_tab_bar.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/tab_aware_sort_button.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list_indexed_item.dart';
import 'package:church_admin/src/features/families/presentation/screens/view_object_details/view_family.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_object_details/view_class.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_object_details/view_service.dart';
import 'package:church_admin/src/features/places/presentation/screens/view_object_details/view_area.dart';
import 'package:church_admin/src/features/places/presentation/screens/view_object_details/view_street.dart';
import 'package:church_admin/src/features/settings/domain/order_by_preference_key.dart';
import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'e2e_backend.dart';
import 'e2e_widget_tester.dart';

class ListSortRobot {
  static const _storedSortTimeout = Duration(seconds: 30);
  static const _storedSortPollInterval = Duration(milliseconds: 500);

  static Map<String, List<Object?>> withFirstKeysReversed(
    Map<String, List<Object?>> sorts,
  ) => {
    for (final MapEntry(:key, :value) in sorts.entries)
      key: [
        {
          ...(value.first as Map? ??
              (throw StateError('A stored sort key is never null'))),
          'value': 'desc',
        },
        ...value.skip(1),
      ],
  };

  final WidgetTester tester;

  const ListSortRobot(this.tester);

  Future<void> openArea(String id) => _push(
    ViewAreaRoute(id: id),
    find.byWidgetPredicate(
      (widget) => widget is ViewArea && widget.areaId == id,
    ),
  );

  Future<void> openService(String id) => _push(
    ViewServiceRoute(id: id),
    find.byWidgetPredicate(
      (widget) => widget is ViewService && widget.serviceId == id,
    ),
  );

  Future<void> openStreet(String id) => _push(
    ViewStreetRoute(id: id),
    find.byWidgetPredicate(
      (widget) => widget is ViewStreet && widget.streetId == id,
    ),
  );

  Future<void> openFamily(String id) => _push(
    ViewFamilyRoute(id: id),
    find.byWidgetPredicate(
      (widget) => widget is ViewFamily && widget.familyId == id,
    ),
  );

  Future<void> openClass(String id) => _push(
    ViewClassRoute(id: id),
    find.byWidgetPredicate(
      (widget) => widget is ViewClass && widget.classId == id,
    ),
  );

  Future<void> showTab(int index) async {
    await tester.tapOn(_onTopScreen(find.byKey(ChipTabBarKeys.tab(index))));
  }

  Future<void> reverseFirstSortKey() async {
    final sheet = find.byType(ListArrangementSheet);

    await tester.tapOn(_onTopScreen(find.byKey(TabAwareSortButtonKeys.button)));
    await tester.tapOn(find.byKey(OrderByWidgetKeys.directionToggle));
    await tester.tapOn(find.byKey(ListArrangementSheetKeys.save));
    await tester.waitForAbsent(sheet);
  }

  /// Waits for the list on the selected tab to show exactly [ids], in order.
  Future<void> expectListOrder(List<String> ids) async {
    final stopwatch = Stopwatch()..start();
    List<String>? shownIds;

    while (!const ListEquality<String>().equals(shownIds, ids)) {
      if (stopwatch.elapsed > E2eWidgetTester.defaultTimeout) {
        throw tester.failureShowingScreen(
          'The list showed $shownIds instead of $ids; '
          '${_describeSelectedTab()}',
        );
      }
      await tester.pump(E2eWidgetTester.pollInterval);
      shownIds = _shownIdsOfListContaining(ids.first);
    }
  }

  Future<void> expectEachTabOrder(List<List<String>> idsByTab) async {
    for (final (tab, ids) in idsByTab.indexed) {
      await showTab(tab);
      await expectListOrder(ids);
    }
  }

  /// Reverses the first sort key of every tab, checking the order before and
  /// after, and leaves each tab sorted as [idsByTab] reversed.
  Future<void> reverseEachTab(List<List<String>> idsByTab) async {
    for (final (tab, ids) in idsByTab.indexed) {
      await showTab(tab);
      await expectListOrder(ids);
      await reverseFirstSortKey();
      await expectListOrder(ids.reversed.toList());
    }
  }

  /// The sort each list of [lists] has stored for the user, by storage key.
  Future<Map<String, List<Object?>>> storedSorts(
    String uid,
    List<OrderByPreferenceKey> lists,
  ) async {
    final stored = await E2eBackend.orderByPreferencesOf(uid);

    return {
      for (final list in lists)
        list.storageKey: switch (stored[list.storageKey]) {
          final List<Object?> sort => sort,
          final missing => throw TestFailure(
            'No stored sort for ${list.storageKey}: $missing',
          ),
        },
    };
  }

  Future<void> expectStoredSorts(
    String uid,
    Map<String, List<Object?>> expected,
  ) async {
    final stopwatch = Stopwatch()..start();
    var stored = <String, dynamic>{};

    while (!_storesAll(stored, expected)) {
      if (stopwatch.elapsed > _storedSortTimeout) {
        throw TestFailure('Stored sorts $stored do not include $expected');
      }
      await Future<void>.delayed(_storedSortPollInterval);
      stored = await E2eBackend.orderByPreferencesOf(uid);
    }
  }

  bool _storesAll(Map<String, dynamic> stored, Map<String, dynamic> expected) =>
      expected.entries.every(
        (entry) => const DeepCollectionEquality().equals(
          _withoutDisplayNames(stored[entry.key]),
          _withoutDisplayNames(entry.value),
        ),
      );

  // A sort written back by the app names a redirected field with its alias
  // and label, which the seeded defaults leave out; neither changes the sort.
  Object? _withoutDisplayNames(Object? json) => switch (json) {
    final Map<Object?, Object?> map => {
      for (final MapEntry(:key, :value) in map.entries)
        if (key != 'alias' && key != 'label') key: _withoutDisplayNames(value),
    },
    final List<Object?> list => [
      for (final item in list) _withoutDisplayNames(item),
    ],
    _ => json,
  };

  List<String>? _shownIdsOfListContaining(String id) {
    final rows = _onTopScreen(
      find.byWidgetPredicate(
        (widget) =>
            widget is ViewableObjectListIndexedItem &&
            widget.items.any((item) => _idOf(item) == id),
      ),
    );

    return switch (rows.evaluate().firstOrNull?.widget) {
      final ViewableObjectListIndexedItem row => [
        for (final item in row.items) ?_idOf(item),
      ],
      _ => null,
    };
  }

  String _describeSelectedTab() {
    final index = _selectedTabIndex();
    if (index == null) return 'no tab was selected';

    final list = find.descendant(
      of: _onTopScreen(
        find.byWidgetPredicate(
          (widget) => widget is LazyTabPage && widget.index == index,
        ),
      ),
      matching: find.byWidgetPredicate(
        (widget) => widget is ViewableObjectList,
      ),
    );
    final shown = switch (list.evaluate().firstOrNull?.widget) {
      ViewableObjectList(:final objectsController) =>
        switch (objectsController.currentFilteredObjectsOrNull) {
          null =>
            'a spinner, no items having arrived '
                '(loading: ${objectsController.isLoading})',
          [] => 'no items (loading: ${objectsController.isLoading})',
          final items => 'the items ${items.map(_idOf).toList()}',
        },
      _ => 'nothing, its list not being built',
    };

    return 'tab $index was selected and showed $shown';
  }

  int? _selectedTabIndex() {
    for (int index = 0; ; index++) {
      final tab = _onTopScreen(find.byKey(ChipTabBarKeys.tab(index)));
      final chip = tab.evaluate().firstOrNull?.widget;
      if (chip is! ChoiceChip) return null;
      if (chip.selected) return index;
    }
  }

  // While a pushed screen animates in, the screen below it is still on
  // stage with the same keys; the route pushed last is built last.
  Finder _onTopScreen(Finder finder) => find.descendant(
    of: find.byWidgetPredicate((widget) => widget is ViewObjectDetails).last,
    matching: finder,
  );

  String? _idOf(Viewable item) => item is ViewableWithID ? item.id : null;

  Future<void> _push(AppRoute route, Finder screen) async {
    final navigatorContext =
        globalProviderContainer
            .read(AppRouter.provider)
            .navigatorKey
            .currentContext ??
        (throw StateError('The app router is not mounted'));
    unawaited(route.push(navigatorContext));
    await tester.waitFor(screen);
    await _scrollTabsIntoView();
  }

  // The tabs sit below the expanded app bar and the screen's details, out of
  // the built area on screens with long details. Jumping the outer scroll to
  // its end pins them under the app bar, past the screen's scroll snapping.
  Future<void> _scrollTabsIntoView() async {
    final screenBody = await tester.waitFor(
      _onTopScreen(find.byType(NestedScrollView)),
    );
    final outerScroll = tester
        .state<NestedScrollViewState>(screenBody.first)
        .outerController;

    final firstTab = _onTopScreen(
      find.byKey(ChipTabBarKeys.tab(0)),
    ).hitTestable();
    final stopwatch = Stopwatch()..start();
    bool isScrolledToTabs() =>
        firstTab.evaluate().isNotEmpty &&
        outerScroll.position.pixels == outerScroll.position.maxScrollExtent;

    while (!isScrolledToTabs()) {
      if (stopwatch.elapsed > E2eWidgetTester.defaultTimeout) {
        throw tester.failureShowingScreen(
          'The screen tabs never came into view',
        );
      }
      outerScroll.jumpTo(outerScroll.position.maxScrollExtent);
      await tester.pump(E2eWidgetTester.pollInterval);
    }
  }
}
