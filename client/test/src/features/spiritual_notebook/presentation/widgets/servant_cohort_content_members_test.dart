import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/content_fixtures.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const servantsCohort = CoreCohort(
    id: 'servants-1',
    ref: 'svc:service-1:servants',
    name: 'خدام ابتدائي',
    kind: CoreCohortKind.servants,
    deleted: false,
  );
  const member = CohortMemberSummary(
    personRef: 'person-1',
    linked: true,
    markedToday: true,
    completeDaysLast7: 6,
    streak: 5,
    level: 2,
    part: 1,
    needsEncouragement: false,
    treeThirstState: TreeThirstState.watered,
  );

  group('ServantCohortContent', () {
    testWidgets('under a member are his tree and his last seven days', (
      tester,
    ) async {
      final withTree = CohortMemberSummary.fromJson(const {
        'person_ref': 'person-2',
        'linked': true,
        'days_7d': [true, true, false, true, true, false, true],
        'tree': {
          'stage': 3,
          'shape': 'sprout',
          'thirst_level': 1,
          'thirsty_since': null,
        },
        'tree_thirst_state': 'watered',
      });

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: ContentFixtures.loaded(classCohort, [withTree]),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
      );

      expect(
        find.byKey(ServantMemberTileKeys.treeFor(withTree.personRef)),
        findsOneWidget,
      );
      expect(
        find.byKey(ServantMemberTileKeys.lastDaysFor(withTree.personRef)),
        findsOneWidget,
      );
    });

    testWidgets("a member's tree is as thirsty as the Core says, whatever "
        'its thirst level', (tester) async {
      final thirsty = CohortMemberSummary.fromJson(const {
        'person_ref': 'person-2',
        'linked': true,
        'tree': {
          'stage': 3,
          'shape': 'sprout',
          'thirst_level': 4,
          'thirsty_since': '2026-11-30T22:00:00.000Z',
        },
        'tree_thirst_state': 'thirsty',
      });

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: ContentFixtures.loaded(classCohort, [thirsty]),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
      );

      final icon = find.descendant(
        of: find.byKey(ServantMemberTileKeys.treeFor(thirsty.personRef)),
        matching: find.byKey(ServantMemberTreeStateKeys.icon),
      );
      expect(
        tester.widget<Icon>(icon).color,
        SpiritualNotebookColors.of(
          tester.element(icon),
        ).thirstColor(thirsty.treeThirstState),
      );
    });

    testWidgets('a member from a Core without the tree and the seven days '
        'shows neither', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: ContentFixtures.loaded(classCohort, const [member]),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
      );

      expect(
        find.byKey(ServantMemberTileKeys.treeFor(member.personRef)),
        findsNothing,
      );
      expect(
        find.byKey(ServantMemberTileKeys.lastDaysFor(member.personRef)),
        findsNothing,
      );
    });

    testWidgets("tapping a member opens him with Church Admin's name", (
      tester,
    ) async {
      const person = ResolvedPersonInfo(
        personRef: 'person-1',
        displayName: 'ماركو مينا',
      );
      final opened = <ResolvedPersonInfo>[];

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: ContentFixtures.loaded(
            classCohort,
            const [member],
            directory: const {'person-1': person},
          ),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: opened.add,
        ),
      );
      await tester.tap(find.byKey(ServantMemberTileKeys.selfFor('person-1')));

      expect(opened, [person]);
    });
  });
}
