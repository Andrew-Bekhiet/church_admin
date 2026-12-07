import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_spiritual_notebook.dart';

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
    testWidgets('a class shows its requests counter, its board and '
        '«شجّع الكل»', (tester) async {
      await pumpSpiritualNotebookApp(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          canSwitchCohort: false,
          pendingRequestsCount: 3,
          state: ServantCohortLoaded(
            cohortId: classCohort.id,
            summary: CohortSummary(
              cohortId: classCohort.id,
              day: '2026-12-01',
              items: const [member],
            ),
            directory: const {},
            filter: ServantCohortFilter.all,
          ),
          onRefresh: () async {},
          onPickCohort: () {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
          onEncourageAll: () {},
          onOpenLeaderboard: () {},
        ),
      );

      expect(
        find.byKey(ServantCohortContentKeys.statPendingRequests),
        findsOneWidget,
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

    testWidgets('a servants cohort has no requests counter and no board', (
      tester,
    ) async {
      await pumpSpiritualNotebookApp(
        tester,
        ServantCohortContent(
          cohort: servantsCohort,
          canSwitchCohort: true,
          pendingRequestsCount: 0,
          state: ServantCohortLoaded(
            cohortId: servantsCohort.id,
            summary: CohortSummary(
              cohortId: servantsCohort.id,
              day: '2026-12-01',
              items: const [member],
            ),
            directory: const {},
            filter: ServantCohortFilter.all,
          ),
          onRefresh: () async {},
          onPickCohort: () {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
      );

      expect(
        find.byKey(ServantCohortContentKeys.statPendingRequests),
        findsNothing,
      );
      expect(
        find.byKey(ServantCohortContentKeys.leaderboardCard),
        findsNothing,
      );
      expect(
        find.byKey(ServantCohortContentKeys.encourageAllButton),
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

      await pumpSpiritualNotebookApp(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          canSwitchCohort: false,
          pendingRequestsCount: 0,
          state: ServantCohortLoaded(
            cohortId: classCohort.id,
            summary: CohortSummary(
              cohortId: classCohort.id,
              day: '2026-12-01',
              items: const [member],
            ),
            directory: const {'person-1': person},
            filter: ServantCohortFilter.all,
          ),
          onRefresh: () async {},
          onPickCohort: () {},
          onFilterSelected: (_) {},
          onMemberTap: opened.add,
        ),
      );
      await tester.tap(find.byKey(ServantMemberTileKeys.selfFor('person-1')));

      expect(opened, [person]);
    });

    testWidgets('tapping «محتاجين متابعة» picks that filter', (tester) async {
      final picked = <ServantCohortFilter>[];

      await pumpSpiritualNotebookApp(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          canSwitchCohort: false,
          pendingRequestsCount: 0,
          state: const ServantCohortLoading(),
          onRefresh: () async {},
          onPickCohort: () {},
          onFilterSelected: picked.add,
          onMemberTap: (_) {},
        ),
      );
      await tester.tap(find.byKey(ServantCohortContentKeys.statNeedsFollowUp));

      expect(picked, [ServantCohortFilter.needsFollowUp]);
    });

    testWidgets('a failed load offers to retry instead of the members', (
      tester,
    ) async {
      await pumpSpiritualNotebookApp(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          canSwitchCohort: false,
          pendingRequestsCount: 0,
          state: const ServantCohortLoadFailed(
            CoreServerException(code: 'internal', message: ''),
          ),
          onRefresh: () async {},
          onPickCohort: () {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
      );

      expect(find.byKey(ServantCohortContentKeys.loadFailed), findsOneWidget);
    });
  });
}
