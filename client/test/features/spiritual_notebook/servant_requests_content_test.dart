import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const cohort = CoreCohort(
    id: 'cohort-1',
    ref: 'ref-1',
    name: 'فصل أولى إعدادي',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const provisionalHighLink = LinkRequest(
    id: 'link-1',
    state: 'provisional',
    tier: 'high',
    twin: false,
    source: 'join',
    typedName: 'ماركو مينا',
    held: [],
  );
  const editRequest = EditRequest(
    id: 'edit-1',
    personRef: 'person-1',
    displayName: 'كيرلس بولس',
    state: 'pending',
    changes: {'phone': '01200000000'},
    current: {'phone': '01211111111'},
    note: 'رقم جديد',
  );

  group('ServantRequestsContent', () {
    testWidgets(
      'shows empty state when there are no link or edit requests',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantRequestsContent(
                cohort: cohort,
                state: const ServantRequestsState(),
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
          find.byKey(ServantRequestsScreenKeys.emptyState),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'shows link request cards, approve-all button for provisional high links, '
      'and edit request comparison cards',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantRequestsContent(
                cohort: cohort,
                state: const ServantRequestsState(
                  linkRequests: [provisionalHighLink],
                  editRequests: [editRequest],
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
          find.byKey(ServantRequestsScreenKeys.approveAllButton),
          findsOneWidget,
        );
        expect(
          find.byKey(
            ServantRequestsScreenKeys.linkRequestFor(provisionalHighLink.id),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantRequestsScreenKeys.editRequestFor(editRequest.id)),
          findsOneWidget,
        );
        expect(find.textContaining('01211111111'), findsOneWidget);
        expect(find.textContaining('01200000000'), findsOneWidget);
      },
    );

    testWidgets(
      'exposes toastBanner as a live region when toastMessage is set',
      (tester) async {
        final handle = tester.ensureSemantics();
        const toast = 'تم قبول طلب ماركو مينا';

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantRequestsContent(
                cohort: cohort,
                state: const ServantRequestsState(toastMessage: toast),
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
          find.byKey(ServantRequestsScreenKeys.toastBanner),
          findsOneWidget,
        );
        expect(find.text(toast), findsOneWidget);
        expect(
          tester.getSemantics(
            find
                .descendant(
                  of: find.byKey(ServantRequestsScreenKeys.toastBanner),
                  matching: find.byType(Semantics),
                )
                .first,
          ),
          isSemantics(isLiveRegion: true),
        );
        handle.dispose();
      },
    );

    testWidgets(
      'disables approve-all, approve, and reject buttons while submitting',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantRequestsContent(
                cohort: cohort,
                state: const ServantRequestsState(
                  isSubmitting: true,
                  linkRequests: [provisionalHighLink],
                  editRequests: [editRequest],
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

        final approveAll = tester.widget<TextButton>(
          find.byKey(ServantRequestsScreenKeys.approveAllButton),
        );
        expect(approveAll.onPressed, isNull);

        final linkCardFinder = find.byKey(
          ServantRequestsScreenKeys.linkRequestFor(provisionalHighLink.id),
        );
        final linkApprove = tester.widget<FilledButton>(
          find.descendant(
            of: linkCardFinder,
            matching: find.byType(FilledButton),
          ),
        );
        final linkReject = tester.widget<OutlinedButton>(
          find.descendant(
            of: linkCardFinder,
            matching: find.byType(OutlinedButton),
          ),
        );
        expect(linkApprove.onPressed, isNull);
        expect(linkReject.onPressed, isNull);

        final editCardFinder = find.byKey(
          ServantRequestsScreenKeys.editRequestFor(editRequest.id),
        );
        final editApprove = tester.widget<FilledButton>(
          find.descendant(
            of: editCardFinder,
            matching: find.byType(FilledButton),
          ),
        );
        final editReject = tester.widget<OutlinedButton>(
          find.descendant(
            of: editCardFinder,
            matching: find.byType(OutlinedButton),
          ),
        );
        expect(editApprove.onPressed, isNull);
        expect(editReject.onPressed, isNull);
      },
    );
  });
}
