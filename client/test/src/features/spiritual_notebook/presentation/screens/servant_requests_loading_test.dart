import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../utils.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_requests_fixtures.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

/// The spinner in the pressed button of the requests.
void main() {
  const firstClass = ServantRequestsFixtures.firstClass;
  const pendingLink = ServantRequestsFixtures.pendingLink;
  const provisionalLink = ServantRequestsFixtures.provisionalLink;
  const firstEdit = ServantRequestsFixtures.firstEdit;
  const offline = CoreNetworkException(message: 'Offline');

  late MockCoreSupervisionApi supervisionApi;
  late SpiritualNotebookBootstrapCubit bootstrap;

  setUpAll(() => registerFallbackValue(<String>[]));

  setUp(() {
    supervisionApi = MockCoreSupervisionApi();
    final resolver = MockPersonDirectoryResolver();
    final notebookApi = MockCoreNotebookApi();
    when(() => resolver.resolveAll(any())).thenAnswer((_) async => const {});
    when(notebookApi.getProfiles).thenAnswer((_) async => const []);
    when(
      supervisionApi.getCohorts,
    ).thenAnswer((_) async => const [firstClass]);
    ServantRequestsFixtures.stubRequestsIn(
      supervisionApi,
      firstClass,
      linkRequests: [provisionalLink, pendingLink],
      editRequests: [firstEdit],
    );
    bootstrap = SpiritualNotebookBootstrapCubit(
      notebookApi: notebookApi,
      supervisionApi: supervisionApi,
      forbiddenResponses: const Stream.empty(),
      currentRole: () => const CoreUserRole(
        isPriest: false,
        churchWide: {CoreServantPermission.view},
        byCohortRef: {},
      ),
    );
    initGlobalProviderContainer([
      coreSupervisionApiProvider.overrideWithValue(supervisionApi),
      personDirectoryResolverProvider.overrideWithValue(resolver),
    ]);
  });

  tearDown(() async {
    await bootstrap.close();
    defaultTearDown();
  });

  Future<void> open(WidgetTester tester) async {
    await bootstrap.load();
    await SpiritualNotebookTestApp.pump(
      tester,
      BlocProvider.value(
        value: bootstrap,
        child: const ServantRequestsScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.pump();
    await tester.tap(find.byKey(key));
    await tester.pump();
  }

  /// Presses a button, then again, and lets the Core answer.
  Future<void> waitFor<T>(
    WidgetTester tester, {
    required Key button,
    required Key progress,
    required Completer<T> answer,
    required T result,
    required bool succeeds,
    bool asksFirst = false,
  }) async {
    await press(tester, button);
    if (asksFirst) {
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.tap(find.byKey(button), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));

    expect(find.byKey(progress), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsNothing);

    if (succeeds) {
      answer.complete(result);
    } else {
      answer.completeError(offline);
    }
    await tester.pumpAndSettle();

    expect(find.byKey(progress), findsNothing);
  }

  Future<void> openEdits(WidgetTester tester) async {
    await open(tester);
    await press(
      tester,
      ServantRequestsContentKeys.sectionFor(ServantRequestsSection.edit),
    );
    await tester.pumpAndSettle();
  }

  for (final succeeds in [true, false]) {
    final end = succeeds ? 'the Core answers' : 'the Core fails';

    testWidgets('«اقبل في الفصل» turns alone and sends once until $end', (
      tester,
    ) async {
      final answer = Completer<LinkRequest>();
      Future<LinkRequest> send() => supervisionApi.approveLinkRequest(
        requestId: any(named: 'requestId'),
        opId: any(named: 'opId'),
        personRef: any(named: 'personRef'),
      );
      when(send).thenAnswer((_) => answer.future);
      await open(tester);

      await waitFor(
        tester,
        button: ServantLinkRequestCardKeys.approveFor(provisionalLink.id),
        progress: ServantLinkRequestCardKeys.approveProgressFor(
          provisionalLink.id,
        ),
        answer: answer,
        result: provisionalLink,
        succeeds: succeeds,
      );

      expect(
        find.byKey(ServantLinkRequestCardKeys.approveFor(provisionalLink.id)),
        succeeds ? findsNothing : findsOneWidget,
      );
      verify(send).called(1);
    });

    testWidgets('«ارفض» on a join request turns and sends once until $end', (
      tester,
    ) async {
      final answer = Completer<LinkRequest>();
      Future<LinkRequest> send() => supervisionApi.rejectLinkRequest(
        requestId: any(named: 'requestId'),
        opId: any(named: 'opId'),
      );
      when(send).thenAnswer((_) => answer.future);
      await open(tester);

      await waitFor(
        tester,
        button: ServantLinkRequestCardKeys.rejectFor(pendingLink.id),
        progress: ServantLinkRequestCardKeys.rejectProgressFor(pendingLink.id),
        answer: answer,
        result: pendingLink,
        succeeds: succeeds,
        asksFirst: true,
      );

      expect(
        find.byKey(ServantLinkRequestCardKeys.rejectFor(pendingLink.id)),
        succeeds ? findsNothing : findsOneWidget,
      );
      verify(send).called(1);
    });

    testWidgets('«وافق» on an edit request turns and sends once until $end', (
      tester,
    ) async {
      final answer = Completer<EditRequest>();
      Future<EditRequest> send() => supervisionApi.approveEditRequest(
        requestId: any(named: 'requestId'),
        opId: any(named: 'opId'),
      );
      when(send).thenAnswer((_) => answer.future);
      await openEdits(tester);

      await waitFor(
        tester,
        button: ServantEditRequestCardKeys.approveFor(firstEdit.id),
        progress: ServantEditRequestCardKeys.approveProgressFor(firstEdit.id),
        answer: answer,
        result: firstEdit,
        succeeds: succeeds,
      );

      expect(
        find.byKey(ServantEditRequestCardKeys.approveFor(firstEdit.id)),
        succeeds ? findsNothing : findsOneWidget,
      );
      verify(send).called(1);
    });

    testWidgets('«ارفض» on an edit request turns and sends once until $end', (
      tester,
    ) async {
      final answer = Completer<EditRequest>();
      Future<EditRequest> send() => supervisionApi.rejectEditRequest(
        requestId: any(named: 'requestId'),
        opId: any(named: 'opId'),
        reason: any(named: 'reason'),
      );
      when(send).thenAnswer((_) => answer.future);
      await openEdits(tester);

      await waitFor(
        tester,
        button: ServantEditRequestCardKeys.rejectFor(firstEdit.id),
        progress: ServantEditRequestCardKeys.rejectProgressFor(firstEdit.id),
        answer: answer,
        result: firstEdit,
        succeeds: succeeds,
        asksFirst: true,
      );

      expect(
        find.byKey(ServantEditRequestCardKeys.rejectFor(firstEdit.id)),
        succeeds ? findsNothing : findsOneWidget,
      );
      verify(send).called(1);
    });

    testWidgets('«أكّد المطابقين» turns and sends once until $end', (
      tester,
    ) async {
      final answer = Completer<int>();
      Future<int> send() => supervisionApi.approveAllLinkRequests(
        cohortId: any(named: 'cohortId'),
        opId: any(named: 'opId'),
      );
      when(send).thenAnswer((_) => answer.future);
      await open(tester);

      await waitFor(
        tester,
        button: ServantJoinRequestsListKeys.approveAllButton,
        progress: ServantJoinRequestsListKeys.approveAllProgress,
        answer: answer,
        result: 1,
        succeeds: succeeds,
      );

      expect(
        tester
            .widget<Text>(
              find.byKey(ServantRequestsOutcomeListenerKeys.outcomeMessage),
            )
            .data,
        succeeds ? 'تم تأكيد ${1.requestsInWords}' : offline.userMessage,
      );
      verify(send).called(1);
    });

    testWidgets('the invite button keeps its size, turns and sends once until '
        '$end', (tester) async {
      final answer = Completer<CohortInvite>();
      Future<CohortInvite> send() => supervisionApi.createCohortInvite(
        cohortId: any(named: 'cohortId'),
        opId: any(named: 'opId'),
      );
      when(send).thenAnswer((_) => answer.future);
      await open(tester);
      const button = ServantRequestsInviteKeys.createButton;
      final size = tester.getSize(find.byKey(button));

      await press(tester, button);
      await tester.tap(find.byKey(button), warnIfMissed: false);
      await tester.pump();

      expect(find.byKey(ServantRequestsInviteKeys.progress), findsOneWidget);
      expect(tester.getSize(find.byKey(button)), size);

      if (succeeds) {
        answer.complete(
          CohortInvite(
            token: 'ABCD1234',
            expiresAt: DateTime.utc(2027),
          ),
        );
      } else {
        answer.completeError(offline);
      }
      await tester.pumpAndSettle();

      expect(find.byKey(ServantRequestsInviteKeys.progress), findsNothing);
      expect(
        find.byKey(ServantInviteLinkCardKeys.className),
        succeeds ? findsOneWidget : findsNothing,
      );
      verify(send).called(1);
    });
  }
}
