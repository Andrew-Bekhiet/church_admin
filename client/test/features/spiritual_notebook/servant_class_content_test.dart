import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const studentCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'ref-1',
    name: 'فصل أولى إعدادي',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const servantsCohort = CoreCohort(
    id: 'cohort-2',
    ref: 'ref-2',
    name: 'خدام إعدادي',
    kind: CoreCohortKind.servants,
    deleted: false,
  );
  const activeMember = CohortMemberSummary(
    personRef: 'person-1',
    linked: true,
    markedToday: true,
    completeDays7d: 6,
    streak: 5,
    level: 2,
    part: 1,
    needsEncouragement: false,
    treeThirstState: TreeThirstState.watered,
  );
  const followUpMember = CohortMemberSummary(
    personRef: 'person-2',
    linked: true,
    markedToday: false,
    completeDays7d: 1,
    streak: 0,
    level: 1,
    part: 1,
    needsEncouragement: true,
    treeThirstState: TreeThirstState.wilting,
  );
  const summary = CohortSummary(
    cohortId: 'cohort-1',
    day: '2026-12-01',
    items: [activeMember, followUpMember],
  );
  const directory = {
    'person-1': ResolvedPersonInfo(
      personRef: 'person-1',
      displayName: 'ماركو مينا',
      isCoreOnly: false,
    ),
    'person-2': ResolvedPersonInfo(
      personRef: 'person-2',
      displayName: 'كيرلس بولس',
      isCoreOnly: false,
    ),
  };

  group('ServantClassContent', () {
    testWidgets(
      'shows cohort title, stats, leaderboard card, filter chips, and members '
      'for a student cohort',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantClassContent(
                cohort: studentCohort,
                cohorts: const [studentCohort, servantsCohort],
                pendingRequestsCount: 3,
                state: const ServantClassState(
                  summary: summary,
                  directory: directory,
                ),
                onRefresh: () async {},
                onPickCohort: () {},
                onFilterSelected: (_) {},
                onMemberTap: (_) {},
              ),
            ),
          ),
        );

        expect(find.text('فصلي'), findsOneWidget);
        expect(find.textContaining(studentCohort.name), findsOneWidget);
        expect(
          find.byKey(ServantClassScreenKeys.cohortSwitcher),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantClassScreenKeys.statMarkedToday),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantClassScreenKeys.statNeedsFollowUp),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantClassScreenKeys.statPendingRequests),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantClassScreenKeys.leaderboardCard),
          findsOneWidget,
        );
        for (final filter in ServantClassFilter.values) {
          expect(
            find.byKey(ServantClassScreenKeys.filterChipFor(filter)),
            findsOneWidget,
          );
        }
        expect(find.byKey(ServantClassScreenKeys.memberList), findsOneWidget);
        expect(find.byType(ServantMemberTile), findsNWidgets(2));
      },
    );

    testWidgets(
      'hides pending requests stat card and leaderboard card for a servants '
      'cohort',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantClassContent(
                cohort: servantsCohort,
                cohorts: const [servantsCohort],
                pendingRequestsCount: 4,
                state: const ServantClassState(
                  summary: summary,
                  directory: directory,
                ),
                onRefresh: () async {},
                onPickCohort: () {},
                onFilterSelected: (_) {},
                onMemberTap: (_) {},
              ),
            ),
          ),
        );

        expect(find.text('متابعة الخدام'), findsOneWidget);
        expect(
          find.byKey(ServantClassScreenKeys.statMarkedToday),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantClassScreenKeys.statNeedsFollowUp),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantClassScreenKeys.statPendingRequests),
          findsNothing,
        );
        expect(
          find.byKey(ServantClassScreenKeys.leaderboardCard),
          findsNothing,
        );
      },
    );

    testWidgets(
      'tapping the needs follow-up stat card selects the needsFollowUp filter',
      (tester) async {
        ServantClassFilter? selectedFilter;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantClassContent(
                cohort: studentCohort,
                cohorts: const [studentCohort],
                pendingRequestsCount: 1,
                state: const ServantClassState(
                  summary: summary,
                  directory: directory,
                ),
                onRefresh: () async {},
                onPickCohort: () {},
                onFilterSelected: (filter) => selectedFilter = filter,
                onMemberTap: (_) {},
              ),
            ),
          ),
        );

        await tester.tap(find.byKey(ServantClassScreenKeys.statNeedsFollowUp));
        await tester.pump();

        expect(selectedFilter, ServantClassFilter.needsFollowUp);
      },
    );

    testWidgets(
      'shows error status view when errorMessage is present and summary is null',
      (tester) async {
        const errorText = 'تعذر الاتصال بالخادم';

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantClassContent(
                cohort: studentCohort,
                cohorts: const [studentCohort],
                pendingRequestsCount: 0,
                state: const ServantClassState(errorMessage: errorText),
                onRefresh: () async {},
                onPickCohort: () {},
                onFilterSelected: (_) {},
                onMemberTap: (_) {},
              ),
            ),
          ),
        );

        expect(find.byType(CoreStatusView), findsOneWidget);
        expect(find.text(errorText), findsOneWidget);
      },
    );

    testWidgets(
      'shows empty status view when filteredMembers is empty',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantClassContent(
                cohort: studentCohort,
                cohorts: const [studentCohort],
                pendingRequestsCount: 0,
                state: const ServantClassState(
                  summary: summary,
                  directory: directory,
                  filter: ServantClassFilter.notLinked,
                ),
                onRefresh: () async {},
                onPickCohort: () {},
                onFilterSelected: (_) {},
                onMemberTap: (_) {},
              ),
            ),
          ),
        );

        expect(find.byType(CoreStatusView), findsOneWidget);
        expect(find.byKey(ServantClassScreenKeys.memberList), findsNothing);
      },
    );
  });
}
