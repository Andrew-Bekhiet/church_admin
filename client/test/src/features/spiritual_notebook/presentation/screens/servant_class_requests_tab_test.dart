import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/class_requests_harness.dart';
import '../../support/servant_requests_fixtures.dart'
    show ServantRequestsFixtures;

void main() {
  const firstClass = ClassRequestsHarness.firstClass;
  const secondClass = ClassRequestsHarness.secondClass;
  const pendingLink = ServantRequestsFixtures.pendingLink;
  const joinedLink = ServantRequestsFixtures.joinedLink;

  late ClassRequestsHarness harness;

  setUpAll(ClassRequestsHarness.registerFallbacks);
  setUp(() => harness = ClassRequestsHarness());
  tearDown(() => harness.close());

  group('«الطلبات» in «فصلي»', () {
    testWidgets('counts the shown class alone while the bell counts them all', (
      tester,
    ) async {
      harness.stubWaitingRequests();
      await harness.pumpScreen(tester);

      expect(harness.requestsTab(tester), 'الطلبات (١)');
      expect(harness.bootstrap.state.pendingRequestsCount, 3);
    });

    testWidgets('reads a picked class once, for its count and its list', (
      tester,
    ) async {
      harness.stubWaitingRequests();
      await harness.pumpScreen(tester);

      await harness.openTab(tester, ServantClassTab.requests);

      verify(() => harness.supervisionApi.getLinkRequests(firstClass.id))
          .called(1);
      verifyNever(() => harness.supervisionApi.getLinkRequests(secondClass.id));

      await harness.pick(tester, secondClass);

      verify(() => harness.supervisionApi.getLinkRequests(secondClass.id))
          .called(1);
      verifyNever(() => harness.supervisionApi.getLinkRequests(firstClass.id));
      expect(harness.requestsTab(tester), 'الطلبات (٢)');
    });

    testWidgets("lists the shown class's requests and invites to it alone", (
      tester,
    ) async {
      harness.stubWaitingRequests();
      await harness.pumpScreen(tester);

      await harness.openTab(tester, ServantClassTab.requests);

      expect(harness.requestCard(joinedLink), findsOneWidget);
      expect(harness.requestCard(pendingLink), findsNothing);
      expect(
        find.byKey(ServantRequestsInviteKeys.classFor(secondClass.id)),
        findsNothing,
      );
    });

    testWidgets('while follow-up is off, reads nothing until it is opened', (
      tester,
    ) async {
      await harness.pumpScreen(tester, followUpOn: false);

      expect(harness.requestsTab(tester), 'الطلبات');
      verifyNever(() => harness.supervisionApi.getLinkRequests(any()));
      verifyNever(() => harness.supervisionApi.getEditRequests(any()));

      await harness.openTab(tester, ServantClassTab.requests);

      verify(() => harness.supervisionApi.getEditRequests(firstClass.id))
          .called(1);
      verifyNever(() => harness.supervisionApi.getEditRequests(secondClass.id));
    });

    testWidgets('while follow-up is off, tapping or swiping towards '
        '«المتابعة» neither opens it nor reads for it', (tester) async {
      await harness.pumpScreen(tester, followUpOn: false);

      await harness.openTab(tester, ServantClassTab.followUp);
      await tester.drag(
        find.byKey(ServantCohortPeopleViewKeys.people),
        const Offset(-600, 0),
      );
      await harness.settle(tester);

      expect(find.byKey(ServantCohortPeopleViewKeys.people), findsOneWidget);
      verifyNever(() => harness.supervisionApi.getCohortSummary(any()));
      verifyNever(() => harness.supervisionApi.getLinkRequests(any()));
    });

    testWidgets('says no count while the list is read or when it failed', (
      tester,
    ) async {
      final links = Completer<List<LinkRequest>>();
      await harness.pumpScreen(tester);
      when(
        () => harness.supervisionApi.getLinkRequests(secondClass.id),
      ).thenAnswer((_) => links.future);

      await harness.pick(tester, secondClass);

      expect(harness.requestsTab(tester), 'الطلبات');

      links.completeError(const CoreNetworkException(message: 'Offline'));
      await harness.settle(tester);

      expect(harness.requestsTab(tester), 'الطلبات');
    });

    testWidgets('a decision lowers the count at once, and the bell by one '
        'without reading again', (tester) async {
      harness.stubWaitingRequests();
      final answer = Completer<LinkRequest>();
      when(
        () => harness.supervisionApi.approveLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ).thenAnswer((_) => answer.future);
      await harness.pumpScreen(tester);
      await harness.openTab(tester, ServantClassTab.requests);

      await harness.tapByKey(
        tester,
        ServantJoinedByLinkCardKeys.keepButtonFor(joinedLink.id),
      );

      expect(harness.requestsTab(tester), 'الطلبات (١)');

      clearInteractions(harness.supervisionApi);
      answer.complete(joinedLink);
      await harness.settle(tester);

      expect(harness.requestsTab(tester), 'الطلبات');
      expect(harness.bootstrap.state.pendingRequestsCount, 2);
      verifyNever(() => harness.supervisionApi.getLinkRequests(any()));
      verifyNever(() => harness.supervisionApi.getEditRequests(any()));
    });

    testWidgets('a decision answered after its tab is left still lowers '
        'the bell', (tester) async {
      harness.stubWaitingRequests();
      final answer = Completer<LinkRequest>();
      when(
        () => harness.supervisionApi.approveLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ).thenAnswer((_) => answer.future);
      await harness.pumpScreen(tester);
      await harness.openTab(tester, ServantClassTab.requests);
      await harness.tapByKey(
        tester,
        ServantJoinedByLinkCardKeys.keepButtonFor(joinedLink.id),
      );
      await harness.openTab(tester, ServantClassTab.people);

      answer.complete(joinedLink);
      await harness.settle(tester);

      expect(harness.requestsTab(tester), 'الطلبات');
      expect(harness.bootstrap.state.pendingRequestsCount, 2);
    });

    testWidgets('a decision still on its way when the tab is opened again is '
        'kept', (tester) async {
      harness.stubWaitingRequests();
      final answer = Completer<LinkRequest>();
      when(
        () => harness.supervisionApi.approveLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ).thenAnswer((_) => answer.future);
      await harness.pumpScreen(tester);
      await harness.openTab(tester, ServantClassTab.requests);
      await harness.tapByKey(
        tester,
        ServantJoinedByLinkCardKeys.keepButtonFor(joinedLink.id),
      );
      await harness.openTab(tester, ServantClassTab.people);
      await harness.openTab(tester, ServantClassTab.requests);

      answer.complete(joinedLink);
      await harness.settle(tester);

      expect(harness.requestCard(joinedLink), findsNothing);
    });

    testWidgets('an answer for the class he left changes nothing in the class '
        'he picked', (tester) async {
      harness.stubWaitingRequests();
      final answer = Completer<LinkRequest>();
      when(
        () => harness.supervisionApi.approveLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ).thenAnswer((_) => answer.future);
      await harness.pumpScreen(tester);
      await harness.openTab(tester, ServantClassTab.requests);
      await harness.tapByKey(
        tester,
        ServantJoinedByLinkCardKeys.keepButtonFor(joinedLink.id),
      );

      await harness.pick(tester, secondClass);
      answer.complete(joinedLink);
      await harness.settle(tester);

      expect(harness.requestCard(pendingLink), findsOneWidget);
      expect(harness.requestCard(joinedLink), findsNothing);
      expect(harness.requestsTab(tester), 'الطلبات (٢)');
      expect(
        find.byKey(ServantRequestsOutcomeListenerKeys.outcomeMessage),
        findsNothing,
      );
      expect(harness.bootstrap.state.pendingRequestsCount, 2);
    });

    testWidgets('a list answered late for the class he left does not show in '
        'the class he picked', (tester) async {
      harness.stubWaitingRequests();
      final answer = Completer<List<LinkRequest>>();
      when(
        () => harness.supervisionApi.getLinkRequests(firstClass.id),
      ).thenAnswer((_) => answer.future);
      await harness.pumpScreen(tester);
      await harness.pick(tester, secondClass);
      await harness.openTab(tester, ServantClassTab.requests);

      answer.complete([joinedLink]);
      await harness.settle(tester);

      expect(harness.requestCard(pendingLink), findsOneWidget);
      expect(harness.requestCard(joinedLink), findsNothing);
    });

    testWidgets('of a class he may not review reads nothing and shows none', (
      tester,
    ) async {
      await harness.pumpScreen(
        tester,
        role: CoreUserRole(
          isPriest: false,
          churchWide: const {},
          byCohortRef: {
            firstClass.ref: const {CoreServantPermission.view},
          },
        ),
      );
      await harness.openTab(tester, ServantClassTab.requests);
      clearInteractions(harness.supervisionApi);

      await harness.pick(tester, secondClass);

      expect(
        find.byKey(ServantRequestsViewKeys.nothingToReview),
        findsOneWidget,
      );
      expect(harness.requestsTab(tester), 'الطلبات');
      verifyNever(() => harness.supervisionApi.getLinkRequests(any()));
      verifyNever(() => harness.supervisionApi.getEditRequests(any()));
    });

    testWidgets('asks once, and rejects nothing, when the reject button is '
        'tapped twice in one frame', (tester) async {
      harness.stubRequestsIn(firstClass, linkRequests: [pendingLink]);
      await harness.pumpScreen(tester);
      await harness.openTab(tester, ServantClassTab.requests);
      final reject = find.byKey(
        ServantLinkRequestCardKeys.rejectFor(pendingLink.id),
      );
      await tester.ensureVisible(reject);

      await tester.tap(reject);
      await tester.tap(reject, warnIfMissed: false);
      await harness.settle(tester);

      expect(
        find.byKey(ConfirmationDialogKeys.confirmButton),
        findsOneWidget,
      );
      verifyNever(
        () => harness.supervisionApi.rejectLinkRequest(
          requestId: any(named: 'requestId'),
          opId: any(named: 'opId'),
        ),
      );
    });

    testWidgets('reads its count as words', (tester) async {
      harness.stubWaitingRequests();
      final semantics = tester.ensureSemantics();
      await harness.pumpScreen(tester);

      expect(
        find.bySemanticsLabel(RegExp('الطلبات، طلب واحد')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('a decision whose answer is lost has the bell counted again', (
      tester,
    ) async {
      harness.stubWaitingRequests();
      when(
        () => harness.supervisionApi.approveLinkRequest(
          requestId: joinedLink.id,
          opId: any(named: 'opId'),
          personRef: any(named: 'personRef'),
        ),
      ).thenAnswer(
        (_) async => throw const CoreNetworkException(message: 'Offline'),
      );
      await harness.pumpScreen(tester);
      await harness.openTab(tester, ServantClassTab.requests);
      harness.stubRequestsIn(firstClass);

      await harness.tapByKey(
        tester,
        ServantJoinedByLinkCardKeys.keepButtonFor(joinedLink.id),
      );

      expect(harness.bootstrap.state.pendingRequestsCount, 2);
    });

    for (final (name, leave) in [
      (
        'another class is picked',
        (ClassRequestsHarness harness, WidgetTester tester) =>
            harness.pick(tester, secondClass),
      ),
      (
        'another tab is opened',
        (ClassRequestsHarness harness, WidgetTester tester) =>
            harness.openTab(tester, ServantClassTab.people),
      ),
    ]) {
      testWidgets('a decision that fails after $name is said', (tester) async {
        harness.stubWaitingRequests();
        final answer = Completer<LinkRequest>();
        when(
          () => harness.supervisionApi.approveLinkRequest(
            requestId: joinedLink.id,
            opId: any(named: 'opId'),
            personRef: any(named: 'personRef'),
          ),
        ).thenAnswer((_) => answer.future);
        await harness.pumpScreen(tester);
        await harness.openTab(tester, ServantClassTab.requests);
        await harness.tapByKey(
          tester,
          ServantJoinedByLinkCardKeys.keepButtonFor(joinedLink.id),
        );
        await leave(harness, tester);

        answer.completeError(const CoreNetworkException(message: 'Offline'));
        await harness.settle(tester);

        expect(
          find.byKey(ServantRequestsOutcomeListenerKeys.outcomeMessage),
          findsOneWidget,
        );
      });
    }

    for (final (name, open) in [
      (
        'a tap',
        (ClassRequestsHarness harness, WidgetTester tester) =>
            harness.openTab(tester, ServantClassTab.requests),
      ),
      (
        'a swipe',
        (ClassRequestsHarness harness, WidgetTester tester) async {
          await tester.drag(
            find.byKey(ServantCohortPeopleViewKeys.people),
            const Offset(-600, 0),
          );
          // The page's spring outlasts one settle.
          await harness.settle(tester);
          await harness.settle(tester);
        },
      ),
    ]) {
      testWidgets('opened again by $name, is read again', (tester) async {
        harness.stubWaitingRequests();
        await harness.pumpScreen(tester);
        await harness.openTab(tester, ServantClassTab.requests);
        await harness.openTab(tester, ServantClassTab.people);
        harness.stubRequestsIn(firstClass, linkRequests: [pendingLink]);

        await open(harness, tester);

        expect(harness.requestCard(pendingLink), findsOneWidget);
        expect(harness.requestCard(joinedLink), findsNothing);
      });
    }
  });
}
