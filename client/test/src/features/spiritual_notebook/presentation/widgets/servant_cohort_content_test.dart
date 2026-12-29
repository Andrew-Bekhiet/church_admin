import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
    testWidgets("a class's follow-up holds its place while it is read", (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: const ServantCohortLoading(),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(ServantCohortContentKeys.loading),
          matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('no figure stands as a real one while it is read', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: const ServantCohortLoading(),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(ServantCohortContentKeys.figuresLoading),
          matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        ),
        findsOneWidget,
      );
      for (final figure in [
        ServantCohortContentKeys.statCompletedToday,
        ServantCohortContentKeys.statNeedsFollowUp,
        ServantCohortContentKeys.statThirsty,
      ]) {
        expect(find.byKey(figure), findsNothing);
      }
    });

    testWidgets('a screen reader hears that it is loading once', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: const ServantCohortLoading(),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
      );

      expect(
        find.semantics.byLabel(NotebookSkeleton.semanticLabel),
        findsOne,
      );
      semantics.dispose();
    });

    testWidgets('a class shows its board and «شجّع المحتاجين»', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: _ContentFixtures.loaded(classCohort, const [member]),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
          onEncourageAll: () {},
          onOpenLeaderboard: () {},
        ),
      );

      expect(
        find.byKey(ServantCohortContentKeys.leaderboardCard),
        findsOneWidget,
      );
      expect(
        find.byKey(ServantCohortContentKeys.encourageAllButton),
        findsOneWidget,
      );
    });

    testWidgets('«كمّلوا النهارده» counts who completed today, as the home '
        'card does', (tester) async {
      final markedNotComplete = CohortMemberSummary.fromJson(const {
        'person_ref': 'person-2',
        'linked': true,
        'marked_today': true,
        'days_7d': [true, true, true, true, true, true, false],
      });
      final state = _ContentFixtures.loaded(classCohort, [
        member,
        markedNotComplete,
      ]);

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: state,
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
      );

      String textIn(Key part) =>
          tester
              .widget<Text>(
                find.descendant(
                  of: find.byKey(ServantCohortContentKeys.statCompletedToday),
                  matching: find.byKey(part),
                ),
              )
              .data ??
          '';
      final summary = state.summary;
      expect(
        textIn(ServantStatCardKeys.value),
        '${summary.completedTodayCount.inArabicDigits} من '
        '${summary.linkedCount.inArabicDigits}',
      );
      expect(textIn(ServantStatCardKeys.label), 'كمّلوا النهارده');
    });

    testWidgets('a servants cohort has no board', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: servantsCohort,
          state: _ContentFixtures.loaded(servantsCohort, const [member]),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
          onOpenLeaderboard: () {},
        ),
      );

      expect(
        find.byKey(ServantCohortContentKeys.leaderboardCard),
        findsNothing,
      );
    });

    testWidgets('while follow-up is off it shows «قريبا» and no members, '
        'counters or filters', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: const ServantCohortComingSoon(),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
      );

      expect(find.byKey(ServantCohortContentKeys.comingSoon), findsOneWidget);
      expect(find.byKey(ServantComingSoonCardKeys.pill), findsOneWidget);
      expect(
        find.byKey(ServantCohortContentKeys.statCompletedToday),
        findsNothing,
      );
      expect(
        find.byKey(
          ServantCohortContentKeys.filterChipFor(ServantCohortFilter.all),
        ),
        findsNothing,
      );
    });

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
          state: _ContentFixtures.loaded(classCohort, [withTree]),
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
          state: _ContentFixtures.loaded(classCohort, [thirsty]),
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
          state: _ContentFixtures.loaded(classCohort, const [member]),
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
          state: _ContentFixtures.loaded(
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

    testWidgets('tapping «محتاجين متابعة» picks that filter', (tester) async {
      final picked = <ServantCohortFilter>[];

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: _ContentFixtures.loaded(classCohort, const [member]),
          onRefresh: () async {},
          onFilterSelected: picked.add,
          onMemberTap: (_) {},
        ),
      );
      await tester.tap(find.byKey(ServantCohortContentKeys.statNeedsFollowUp));

      expect(picked, [ServantCohortFilter.needsFollowUp]);
    });

    testWidgets('tapping «شجرتهم عطشانة» picks the thirsty filter', (
      tester,
    ) async {
      final picked = <ServantCohortFilter>[];

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: _ContentFixtures.loaded(classCohort, const [member]),
          onRefresh: () async {},
          onFilterSelected: picked.add,
          onMemberTap: (_) {},
        ),
      );
      await tester.tap(find.byKey(ServantCohortContentKeys.statThirsty));

      expect(picked, [ServantCohortFilter.thirsty]);
    });

    testWidgets('a failed load offers to retry instead of the members', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: const ServantCohortLoadFailed(
            CoreServerException(code: 'internal', message: ''),
          ),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
      );

      expect(find.byKey(ServantCohortContentKeys.loadFailed), findsOneWidget);
      for (final figure in [
        ServantCohortContentKeys.statCompletedToday,
        ServantCohortContentKeys.statNeedsFollowUp,
        ServantCohortContentKeys.statThirsty,
      ]) {
        expect(find.byKey(figure), findsNothing);
      }
    });

    testWidgets('no figure stands as a real one once the load has failed', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: const ServantCohortLoadFailed(
            CoreServerException(code: 'internal', message: ''),
          ),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
      );

      for (final figure in [
        ServantCohortContentKeys.statCompletedToday,
        ServantCohortContentKeys.statNeedsFollowUp,
        ServantCohortContentKeys.statThirsty,
        ServantCohortContentKeys.figuresLoading,
      ]) {
        expect(find.byKey(figure), findsNothing);
      }
    });
  });
}

abstract final class _ContentFixtures {
  static ServantCohortLoaded loaded(
    CoreCohort cohort,
    List<CohortMemberSummary> members, {
    Map<String, ResolvedPersonInfo> directory = const {},
  }) => ServantCohortLoaded(
    cohortId: cohort.id,
    summary: CohortSummary(
      cohortId: cohort.id,
      day: '2026-12-01',
      items: members,
    ),
    directory: directory,
    filter: ServantCohortFilter.all,
  );
}
