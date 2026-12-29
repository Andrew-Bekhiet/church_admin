import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/selection/list_selection_bar.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_with_id.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../utils.dart';
import '../../../support/selection_aware_app_bar_harness.dart';

void main() {
  final harness = SelectionAwareAppBarHarness();

  setUp(harness.setUp);

  tearDown(defaultTearDown);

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
}
