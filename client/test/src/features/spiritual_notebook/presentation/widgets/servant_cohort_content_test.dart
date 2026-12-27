import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_cohort_filter.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_coming_soon_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_tree_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card.dart';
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
          state: ContentFixtures.loaded(classCohort, const [member]),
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
      final state = ContentFixtures.loaded(classCohort, [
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
          state: ContentFixtures.loaded(servantsCohort, const [member]),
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

    testWidgets('tapping «محتاجين متابعة» picks that filter', (tester) async {
      final picked = <ServantCohortFilter>[];

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: ContentFixtures.loaded(classCohort, const [member]),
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
          state: ContentFixtures.loaded(classCohort, const [member]),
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
