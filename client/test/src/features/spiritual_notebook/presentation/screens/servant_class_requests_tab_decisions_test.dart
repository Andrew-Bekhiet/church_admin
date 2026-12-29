import 'dart:async';

import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_class_tab.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_outcome_listener.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_joined_by_link_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/class_requests_harness.dart';
import '../../support/servant_requests_fixtures.dart'
    show ServantRequestsFixtures;

void main() {
  const firstClass = ClassRequestsHarness.firstClass;
  const secondClass = ClassRequestsHarness.secondClass;
  const joinedLink = ServantRequestsFixtures.joinedLink;

  late ClassRequestsHarness harness;

  setUpAll(ClassRequestsHarness.registerFallbacks);
  setUp(() => harness = ClassRequestsHarness());
  tearDown(() => harness.close());

  group('«الطلبات» in «فصلي»', () {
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
  });
}
