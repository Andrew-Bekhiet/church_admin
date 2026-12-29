import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_candidate.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_tier.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/phone_match.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/link_request_written_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_join_requests_list.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_joined_by_link_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_link_request_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_requests_fixtures.dart';

void main() {
  group('ServantJoinRequestsList', () {
    const firstClass = ServantRequestsFixtures.firstClass;
    const secondClass = ServantRequestsFixtures.secondClass;
    const provisionalLink = ServantRequestsFixtures.provisionalLink;
    const pendingLink = ServantRequestsFixtures.pendingLink;
    const joinedLink = ServantRequestsFixtures.joinedLink;

    Future<void> pumpList(
      WidgetTester tester,
      List<CohortRequest<LinkRequest>> requests, {
      bool isSubmitting = false,
      ValueChanged<LinkRequest>? onApprove,
      void Function(LinkRequest, ServantJoinedByLinkAction)? onDecideJoined,
    }) => SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: ServantJoinRequestsList(
          requests: requests,
          isSubmitting: isSubmitting,
          busyJoined: const {},
          onApproveAll: () {},
          onApprove: onApprove ?? (_) {},
          onReject: (_) {},
          onDecideJoined: onDecideJoined ?? (_, _) {},
        ),
      ),
    );

    testWidgets('no join request shows the empty state', (tester) async {
      await pumpList(tester, const []);

      expect(find.byKey(ServantJoinRequestsListKeys.empty), findsOneWidget);
    });

    testWidgets('each request shows the class it waits in', (tester) async {
      await pumpList(tester, const [
        CohortRequest(cohort: firstClass, request: provisionalLink),
        CohortRequest(cohort: secondClass, request: pendingLink),
      ]);

      expect(
        tester
            .widget<Text>(
              find.byKey(
                ServantLinkRequestCardKeys.classNameFor(pendingLink.id),
              ),
            )
            .data,
        secondClass.name,
      );
    });

    testWidgets(
      'a provisional link that matches well offers «أكّد المطابقين»',
      (
        tester,
      ) async {
        await pumpList(tester, const [
          CohortRequest(cohort: firstClass, request: provisionalLink),
        ]);

        expect(
          find.byKey(ServantJoinRequestsListKeys.approveAllButton),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'a pending link, however well it matches, offers no «أكّد المطابقين»',
      (tester) async {
        await pumpList(tester, [
          CohortRequest(
            cohort: firstClass,
            request: LinkRequest(
              id: pendingLink.id,
              state: LinkRequestState.pending,
              tier: LinkRequestTier.high,
              twin: false,
              source: LinkRequestSource.join,
              typedName: pendingLink.typedName,
              held: const [],
            ),
          ),
        ]);

        expect(
          find.byKey(ServantJoinRequestsListKeys.approveAllButton),
          findsNothing,
        );
      },
    );

    testWidgets('joins from the class link alone offer no «أكّد المطابقين»', (
      tester,
    ) async {
      await pumpList(tester, const [
        CohortRequest(cohort: secondClass, request: joinedLink),
      ]);

      expect(
        find.byKey(ServantJoinRequestsListKeys.approveAllButton),
        findsNothing,
      );
    });

    testWidgets('a join from the class link shows as one, with its class', (
      tester,
    ) async {
      await pumpList(tester, const [
        CohortRequest(cohort: firstClass, request: provisionalLink),
        CohortRequest(cohort: secondClass, request: joinedLink),
      ]);

      expect(
        find.descendant(
          of: find.byKey(ServantJoinRequestsListKeys.requestFor(joinedLink.id)),
          matching: find.byKey(
            ServantJoinedByLinkCardKeys.selfFor(joinedLink.id),
          ),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(
                ServantJoinedByLinkCardKeys.classNameFor(joinedLink.id),
              ),
            )
            .data,
        secondClass.name,
      );
    });

    testWidgets('each join from the class link shows what he wrote and '
        'whether the class data holds him', (tester) async {
      const matchedLink = ServantRequestsFixtures.joinedMatchedLink;
      await pumpList(tester, const [
        CohortRequest(cohort: secondClass, request: joinedLink),
        CohortRequest(cohort: firstClass, request: matchedLink),
      ]);

      String? textOf(Key key) => tester.widget<Text>(find.byKey(key)).data;
      expect(
        textOf(ServantJoinedByLinkCardKeys.detailFor(joinedLink.id)),
        joinedLink.written?.summaryIn(t),
      );
      expect(
        textOf(ServantJoinedByLinkCardKeys.tagFor(joinedLink.id)),
        'مش في بيانات الفصل',
      );
      expect(
        textOf(ServantJoinedByLinkCardKeys.detailFor(matchedLink.id)),
        matchedLink.written?.summaryIn(t),
      );
      expect(
        textOf(ServantJoinedByLinkCardKeys.tagFor(matchedLink.id)),
        'موجود في بيانات الفصل',
      );
    });

    testWidgets('while a decision is on its way, a join from the class link '
        'cannot be decided too', (tester) async {
      final decisions = <(LinkRequest, ServantJoinedByLinkAction)>[];
      await pumpList(
        tester,
        const [CohortRequest(cohort: secondClass, request: joinedLink)],
        isSubmitting: true,
        onDecideJoined: (request, action) => decisions.add((request, action)),
      );

      await tester.tap(
        find.byKey(ServantJoinedByLinkCardKeys.keepButtonFor(joinedLink.id)),
      );

      expect(decisions, isEmpty);
    });

    testWidgets('«تمام، سيبه» and «شيله من الفصل» each decide on that join', (
      tester,
    ) async {
      final decisions = <(LinkRequest, ServantJoinedByLinkAction)>[];
      await pumpList(
        tester,
        const [CohortRequest(cohort: secondClass, request: joinedLink)],
        onDecideJoined: (request, action) => decisions.add((request, action)),
      );

      await tester.tap(
        find.byKey(ServantJoinedByLinkCardKeys.keepButtonFor(joinedLink.id)),
      );
      await tester.tap(
        find.byKey(ServantJoinedByLinkCardKeys.removeButtonFor(joinedLink.id)),
      );

      expect(decisions, [
        (joinedLink, ServantJoinedByLinkAction.keep),
        (joinedLink, ServantJoinedByLinkAction.remove),
      ]);
    });

    testWidgets('a link request shows how well it matches and whose phone '
        'matched', (tester) async {
      const request = LinkRequest(
        id: 'link-matched',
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
      await pumpList(tester, const [
        CohortRequest(cohort: firstClass, request: request),
      ]);

      expect(
        tester
            .widget<Chip>(
              find.byKey(ServantLinkRequestCardKeys.tierFor(request.id)),
            )
            .label,
        isA<Text>().having(
          (label) => label.data,
          'data',
          'تطابق قوي',
        ),
      );
      expect(
        find.byKey(ServantLinkRequestCardKeys.phoneMatchFor(request.id)),
        findsOneWidget,
      );
    });

    testWidgets('a pending request with no one to link him to cannot be '
        'approved', (tester) async {
      final approved = <LinkRequest>[];
      final unmatched = LinkRequest(
        id: pendingLink.id,
        state: LinkRequestState.pending,
        tier: LinkRequestTier.weak,
        twin: false,
        source: LinkRequestSource.join,
        typedName: pendingLink.typedName,
        held: const [],
      );
      await pumpList(tester, [
        CohortRequest(cohort: firstClass, request: unmatched),
      ], onApprove: approved.add);

      await tester.tap(
        find.byKey(ServantLinkRequestCardKeys.approveFor(unmatched.id)),
      );

      expect(approved, isEmpty);
    });

    testWidgets('a pending request with a person to link him to can be '
        'approved', (tester) async {
      final approved = <LinkRequest>[];
      await pumpList(tester, const [
        CohortRequest(cohort: firstClass, request: pendingLink),
      ], onApprove: approved.add);

      await tester.tap(
        find.byKey(ServantLinkRequestCardKeys.approveFor(pendingLink.id)),
      );

      expect(approved, [pendingLink]);
    });

    testWidgets(
      'while a decision is on its way, approving again does nothing',
      (
        tester,
      ) async {
        final approved = <LinkRequest>[];
        await pumpList(
          tester,
          const [CohortRequest(cohort: firstClass, request: pendingLink)],
          isSubmitting: true,
          onApprove: approved.add,
        );

        await tester.tap(
          find.byKey(ServantLinkRequestCardKeys.approveFor(pendingLink.id)),
        );

        expect(approved, isEmpty);
      },
    );
  });
}
