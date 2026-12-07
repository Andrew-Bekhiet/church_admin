import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const cohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل أولى إعدادي',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );

  group('ServantRequestsContent', () {
    testWidgets('a cohort with no requests shows the empty state', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServantRequestsContent(
              cohort: cohort,
              state: const ServantRequestsLoaded(
                cohortId: 'cohort-1',
                linkRequests: [],
                editRequests: [],
                directory: {},
              ),
              onRefresh: () async {},
              onOpenInvite: () {},
              onApproveAllLinks: () {},
              onApproveLink: (_) {},
              onRejectLink: (_) {},
              onApproveEdit: (_) {},
              onRejectEdit: (_) {},
            ),
          ),
        ),
      );

      expect(
        find.byKey(ServantRequestsContentKeys.emptyState),
        findsOneWidget,
      );
    });

    testWidgets(
      'a pending link, however well it matches, offers no «قبول الكل»',
      (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantRequestsContent(
                cohort: cohort,
                state: const ServantRequestsLoaded(
                  cohortId: 'cohort-1',
                  linkRequests: [
                    LinkRequest(
                      id: 'link-1',
                      state: LinkRequestState.pending,
                      tier: LinkRequestTier.high,
                      twin: false,
                      source: LinkRequestSource.join,
                      typedName: 'ماركو مينا',
                      held: [],
                    ),
                  ],
                  editRequests: [],
                  directory: {},
                ),
                onRefresh: () async {},
                onOpenInvite: () {},
                onApproveAllLinks: () {},
                onApproveLink: (_) {},
                onRejectLink: (_) {},
                onApproveEdit: (_) {},
                onRejectEdit: (_) {},
              ),
            ),
          ),
        );

        expect(
          find.byKey(ServantRequestsListKeys.approveAllButton),
          findsNothing,
        );
      },
    );

    testWidgets('a link request shows how well it matches and whose phone '
        'matched', (tester) async {
      const request = LinkRequest(
        id: 'link-1',
        state: LinkRequestState.provisional,
        tier: LinkRequestTier.high,
        twin: false,
        source: LinkRequestSource.join,
        typedName: 'مينا عادل',
        held: [
          LinkRequestCandidate(
            personRef: '5512',
            name: 'مينا عادل فهيم',
            phoneMatches: PhoneMatch.father,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServantRequestsContent(
              cohort: cohort,
              state: const ServantRequestsLoaded(
                cohortId: 'cohort-1',
                linkRequests: [request],
                editRequests: [],
                directory: {},
              ),
              onRefresh: () async {},
              onOpenInvite: () {},
              onApproveAllLinks: () {},
              onApproveLink: (_) {},
              onRejectLink: (_) {},
              onApproveEdit: (_) {},
              onRejectEdit: (_) {},
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(ServantLinkRequestCardKeys.tierFor(request.id)),
          matching: find.text(LinkRequestTier.high.label),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(ServantLinkRequestCardKeys.phoneMatchFor(request.id)),
        findsOneWidget,
      );
    });

    testWidgets('a phone edit shows the number Church Admin holds as the '
        "current one, as the Core keeps none of Church Admin's numbers", (
      tester,
    ) async {
      const request = EditRequest(
        id: 'edit-1',
        personRef: 'person-1',
        displayName: 'كيرلس بولس',
        state: 'pending',
        changes: {EditRequestField.phone: '+201200000000'},
        current: {EditRequestField.phone: null},
      );
      const record = ResolvedPersonInfo(
        personRef: 'person-1',
        displayName: 'كيرلس بولس',
        phone: '01211111111',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServantRequestsContent(
              cohort: cohort,
              state: const ServantRequestsLoaded(
                cohortId: 'cohort-1',
                linkRequests: [],
                editRequests: [request],
                directory: {'person-1': record},
              ),
              onRefresh: () async {},
              onOpenInvite: () {},
              onApproveAllLinks: () {},
              onApproveLink: (_) {},
              onRejectLink: (_) {},
              onApproveEdit: (_) {},
              onRejectEdit: (_) {},
            ),
          ),
        ),
      );

      final current = tester.widget<Text>(
        find.byKey(
          ServantEditRequestCardKeys.currentFor(
            request.id,
            EditRequestField.phone,
          ),
        ),
      );
      expect(current.data, contains(record.phone));
      expect(current.data, contains(EditRequestField.phone.label));
    });

    testWidgets(
      'while a decision is on its way, approving again does nothing',
      (
        tester,
      ) async {
        const request = LinkRequest(
          id: 'link-1',
          state: LinkRequestState.pending,
          tier: LinkRequestTier.medium,
          twin: false,
          source: LinkRequestSource.join,
          typedName: 'مريم',
          held: [],
        );
        final approved = <LinkRequest>[];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantRequestsContent(
                cohort: cohort,
                state: ServantRequestsSubmitting.from(
                  const ServantRequestsLoaded(
                    cohortId: 'cohort-1',
                    linkRequests: [request],
                    editRequests: [],
                    directory: {},
                  ),
                ),
                onRefresh: () async {},
                onOpenInvite: () {},
                onApproveAllLinks: () {},
                onApproveLink: approved.add,
                onRejectLink: (_) {},
                onApproveEdit: (_) {},
                onRejectEdit: (_) {},
              ),
            ),
          ),
        );
        await tester.tap(
          find.byKey(ServantLinkRequestCardKeys.approveFor(request.id)),
        );

        expect(approved, isEmpty);
      },
    );
  });
}
